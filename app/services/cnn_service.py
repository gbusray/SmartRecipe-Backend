from __future__ import annotations

import base64
from io import BytesIO
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

import httpx
import torch
import torch.nn.functional as F
from PIL import Image, ImageOps
from torchvision import models, transforms


class EfficientNetFoodClassifier:
    """Runs Food-101 inference using a fine-tuned EfficientNet-B1 checkpoint."""

    def __init__(
        self,
        weights_path: str | Path,
        class_names: list[str],
        image_size: int = 240,
        device: str | None = None,
    ) -> None:
        self.weights_path = Path(weights_path)
        self.class_names = class_names
        self.image_size = image_size
        self.device = torch.device(
            device or ("cuda" if torch.cuda.is_available() else "cpu")
        )

        # Standard ImageNet/EfficientNet normalization for Food-101 evaluation
        self.preprocess = transforms.Compose(
            [
                transforms.Resize((self.image_size, self.image_size)),
                transforms.ToTensor(),
                transforms.Normalize(
                    mean=[0.485, 0.456, 0.406],
                    std=[0.229, 0.224, 0.225],
                ),
            ]
        )

        self.model = self._load_model()

    def _load_model(self) -> torch.nn.Module:
        """Instantiate EfficientNet-B1 with num_classes matching Food-101 and load weights."""
        model = models.efficientnet_b1(weights=None)
        in_features = model.classifier[1].in_features
        model.classifier[1] = torch.nn.Linear(in_features, len(self.class_names))

        checkpoint = torch.load(self.weights_path, map_location=self.device)
        state_dict = (
            checkpoint.get("model_state_dict")
            or checkpoint.get("state_dict")
            or checkpoint
        )
        # Strip 'module.' prefix if trained with DataParallel
        cleaned_state_dict = {
            (k[7:] if k.startswith("module.") else k): v for k, v in state_dict.items()
        }

        model.load_state_dict(cleaned_state_dict, strict=True)
        model.to(self.device)
        model.eval()
        return model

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

        # Apply EXIF orientation before converting to RGB
        image = ImageOps.exif_transpose(image)
        return image.convert("RGB")

    @torch.inference_mode()
    def predict_from_source(self, image_source: str, top_k: int = 3) -> dict[str, Any]:
        """Predict the top-k Food-101 classes for an image URL, data URI, or file path."""
        pil_image = self._load_pil_image(image_source)
        input_tensor = self.preprocess(pil_image).unsqueeze(0).to(self.device)

        logits = self.model(input_tensor)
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

        best = predictions[0]
        return {
            "predictedClass": best["label"],
            "confidence": best["confidence"],
            "topPredictions": predictions,
            "model": "efficientnet_b1_food101",
        }