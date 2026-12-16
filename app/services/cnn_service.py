from __future__ import annotations

import base64
from dataclasses import dataclass
from io import BytesIO
from pathlib import Path
import time
from typing import Any, Callable, Sequence
from urllib.parse import urlparse

import httpx
import torch
import torch.nn.functional as F
from PIL import Image, ImageOps
from torchvision import models, transforms


@dataclass(frozen=True)
class CnnModelSpec:
    """Configuration describing a supported Food-101 CNN architecture."""

    model_id: str
    display_name: str
    weight_filenames: tuple[str, ...]
    image_size: int
    head_type: str  # "fc" | "classifier_1" | "classifier_3" | "classifier_linear" | "classifier_6"
    builder: Callable[..., torch.nn.Module]


CNN_MODEL_SPECS: tuple[CnnModelSpec, ...] = (
    CnnModelSpec(
        model_id="resnet50",
        display_name="ResNet-50",
        weight_filenames=("resnet50_finetuned_70ep.pth", "resnet50_food101.pth"),
        image_size=224,
        head_type="fc",
        builder=models.resnet50,
    ),
    CnnModelSpec(
        model_id="efficientnetb1",
        display_name="EfficientNet-B1",
        weight_filenames=("efficientnetb1_finetuned_70ep.pth", "efficientnet_b1_food101.pth"),
        image_size=240,
        head_type="classifier_1",
        builder=models.efficientnet_b1,
    ),
    CnnModelSpec(
        model_id="mobilenetv3",
        display_name="MobileNetV3-Large",
        weight_filenames=("mobilenetv3_finetuned_70ep.pth", "mobilenet_v3_large_food101.pth"),
        image_size=224,
        head_type="classifier_3",
        builder=models.mobilenet_v3_large,
    ),
    CnnModelSpec(
        model_id="densenet121",
        display_name="DenseNet-121",
        weight_filenames=("densenet121_finetuned_70ep.pth", "densenet121_food101.pth"),
        image_size=224,
        head_type="classifier_linear",
        builder=models.densenet121,
    ),
    CnnModelSpec(
        model_id="vgg16",
        display_name="VGG-16",
        weight_filenames=("vgg16_finetuned_70ep.pth", "vgg16_food101.pth"),
        image_size=224,
        head_type="classifier_6",
        builder=models.vgg16,
    ),
)


class FoodCNNRegistry:
    """Lazy-loading multi-model registry for Food-101 image classification and comparison."""

    def __init__(
        self,
        models_dir: str | Path | Sequence[str | Path],
        class_names: list[str],
        device: str | None = None,
    ) -> None:
        if isinstance(models_dir, (str, Path)):
            self.search_dirs = [Path(models_dir)]
        else:
            self.search_dirs = [Path(d) for d in models_dir]

        self.class_names = class_names
        self.device = torch.device(
            device or ("cuda" if torch.cuda.is_available() else "cpu")
        )
        self._specs: dict[str, CnnModelSpec] = {spec.model_id: spec for spec in CNN_MODEL_SPECS}
        self._cache: dict[str, tuple[torch.nn.Module, transforms.Compose, Path]] = {}

    def _resolve_weights_path(self, spec: CnnModelSpec) -> Path | None:
        for base_dir in self.search_dirs:
            for filename in spec.weight_filenames:
                candidate = base_dir / filename
                if candidate.exists():
                    return candidate
        return None

    def list_models(self) -> list[dict[str, Any]]:
        """Return all known CNN architectures with local checkpoint availability."""
        items: list[dict[str, Any]] = []
        for spec in CNN_MODEL_SPECS:
            weights_path = self._resolve_weights_path(spec)
            items.append(
                {
                    "id": spec.model_id,
                    "name": spec.display_name,
                    "available": weights_path is not None,
                    "weightsFile": weights_path.name if weights_path else None,
                    "imageSize": spec.image_size,
                }
            )
        return items

    def get_default_model_id(self) -> str | None:
        """Return the highest-priority available model ID (prefers ResNet-50, then EfficientNet-B1)."""
        for item in self.list_models():
            if item["available"]:
                return str(item["id"])
        return None

    def _build_architecture(self, spec: CnnModelSpec) -> torch.nn.Module:
        model = spec.builder(weights=None)
        num_classes = len(self.class_names)

        if spec.head_type == "fc":
            in_features = model.fc.in_features
            model.fc = torch.nn.Linear(in_features, num_classes)
        elif spec.head_type == "classifier_1":
            in_features = model.classifier[1].in_features
            model.classifier[1] = torch.nn.Linear(in_features, num_classes)
        elif spec.head_type == "classifier_3":
            in_features = model.classifier[3].in_features
            model.classifier[3] = torch.nn.Linear(in_features, num_classes)
        elif spec.head_type == "classifier_linear":
            in_features = model.classifier.in_features
            model.classifier = torch.nn.Linear(in_features, num_classes)
        elif spec.head_type == "classifier_6":
            in_features = model.classifier[6].in_features
            model.classifier[6] = torch.nn.Linear(in_features, num_classes)
        else:
            raise ValueError(f"Unsupported head_type: {spec.head_type}")

        return model

    def _get_loaded_model(self, model_id: str) -> tuple[CnnModelSpec, torch.nn.Module, transforms.Compose, Path]:
        spec = self._specs.get(model_id)
        if not spec:
            raise ValueError(f"Unknown CNN model '{model_id}'.")

        if model_id in self._cache:
            model, preprocess, weights_path = self._cache[model_id]
            return spec, model, preprocess, weights_path

        weights_path = self._resolve_weights_path(spec)
        if not weights_path:
            raise FileNotFoundError(f"Checkpoint not found for model '{model_id}'.")

        model = self._build_architecture(spec)
        checkpoint = torch.load(weights_path, map_location=self.device)
        state_dict = (
            checkpoint.get("model_state_dict")
            or checkpoint.get("state_dict")
            or checkpoint
        )
        cleaned_state_dict = {
            (k[7:] if k.startswith("module.") else k): v for k, v in state_dict.items()
        }
        model.load_state_dict(cleaned_state_dict, strict=True)
        model.to(self.device)
        model.eval()

        preprocess = transforms.Compose(
            [
                transforms.Resize((spec.image_size, spec.image_size)),
                transforms.ToTensor(),
                transforms.Normalize(
                    mean=[0.485, 0.456, 0.406],
                    std=[0.229, 0.224, 0.225],
                ),
            ]
        )

        self._cache[model_id] = (model, preprocess, weights_path)
        return spec, model, preprocess, weights_path

    def _load_pil_image(self, image_source: str) -> Image.Image:
        """Load a PIL RGB image from a data URI, local path, or HTTP(S) URL."""
        if image_source.startswith("data:image/"):
            _, encoded = image_source.split(",", 1)
            raw_bytes = base64.b64decode(encoded)
            image = Image.open(BytesIO(raw_bytes))
        else:
            parsed = urlparse(image_source)
            if parsed.scheme in {"http", "https"}:
                with httpx.Client(timeout=15.0) as client:
                    response = client.get(image_source)
                    response.raise_for_status()
                    image = Image.open(BytesIO(response.content))
            else:
                image = Image.open(Path(image_source))

        image = ImageOps.exif_transpose(image)
        return image.convert("RGB")

    @torch.inference_mode()
    def _predict_pil(
        self,
        pil_image: Image.Image,
        model_id: str,
        top_k: int = 3,
    ) -> dict[str, Any]:
        started = time.perf_counter()
        spec, model, preprocess, weights_path = self._get_loaded_model(model_id)
        input_tensor = preprocess(pil_image).unsqueeze(0).to(self.device)

        logits = model(input_tensor)
        probabilities = F.softmax(logits, dim=1).squeeze(0)

        k = min(top_k, len(self.class_names))
        top_probs, top_indices = torch.topk(probabilities, k=k)

        predictions = [
            {
                "label": self.class_names[idx.item()],
                "confidence": round(float(prob.item()), 4),
            }
            for prob, idx in zip(top_probs, top_indices)
        ]

        elapsed_ms = round((time.perf_counter() - started) * 1000, 1)
        best = predictions[0]
        return {
            "modelId": spec.model_id,
            "modelName": spec.display_name,
            "weightsFile": weights_path.name,
            "predictedClass": best["label"],
            "confidence": best["confidence"],
            "topPredictions": predictions,
            "inferenceMs": elapsed_ms,
            "model": weights_path.stem,
        }

    def predict_from_source(
        self,
        image_source: str,
        model_id: str | None = None,
        top_k: int = 3,
    ) -> dict[str, Any]:
        """Predict top-k Food-101 classes using the requested (or default) available model."""
        target_id = model_id or self.get_default_model_id()
        if not target_id:
            raise RuntimeError("No CNN model checkpoints are available on the server.")
        # Fall back cleanly if the requested model checkpoint is not yet installed
        if not self._resolve_weights_path(self._specs[target_id]):
            fallback_id = self.get_default_model_id()
            if not fallback_id:
                raise RuntimeError("No CNN model checkpoints are available on the server.")
            target_id = fallback_id

        pil_image = self._load_pil_image(image_source)
        return self._predict_pil(pil_image, model_id=target_id, top_k=top_k)

    def compare_all_from_source(
        self,
        image_source: str,
        top_k: int = 3,
    ) -> list[dict[str, Any]]:
        """Run a single image across every available CNN model and return per-model results."""
        available = [m for m in self.list_models() if m["available"]]
        if not available:
            raise RuntimeError("No CNN model checkpoints are available on the server.")

        pil_image = self._load_pil_image(image_source)
        results: list[dict[str, Any]] = []
        for item in available:
            results.append(self._predict_pil(pil_image, model_id=item["id"], top_k=top_k))
        return results


class EfficientNetFoodClassifier:
    """Backward-compatible wrapper around FoodCNNRegistry for single-model callers."""

    def __init__(
        self,
        weights_path: str | Path,
        class_names: list[str],
        image_size: int = 240,
        device: str | None = None,
    ) -> None:
        self.registry = FoodCNNRegistry(
            models_dir=Path(weights_path).parent,
            class_names=class_names,
            device=device,
        )

    def predict_from_source(self, image_source: str, top_k: int = 3) -> dict[str, Any]:
        return self.registry.predict_from_source(
            image_source=image_source,
            model_id="efficientnetb1",
            top_k=top_k,
        )
