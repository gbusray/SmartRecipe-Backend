from __future__ import annotations

import logging
from typing import Any, List, Optional

from fastapi import APIRouter, HTTPException, Request, status
from pydantic import BaseModel, Field

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/cnn", tags=["CNN Models"])


class CnnModelInfo(BaseModel):
    """Availability and metadata for a configured CNN architecture."""

    id: str
    name: str
    available: bool
    weightsFile: Optional[str] = None
    imageSize: int


class CnnCompareRequest(BaseModel):
    """Request payload for running one image across all available CNN models."""

    imageSource: str = Field(min_length=5)
    topK: int = Field(default=3, ge=1, le=5)


class CnnPredictionItem(BaseModel):
    label: str
    confidence: float


class CnnModelComparisonResult(BaseModel):
    modelId: str
    modelName: str
    weightsFile: str
    predictedClass: str
    confidence: float
    topPredictions: List[CnnPredictionItem]
    inferenceMs: float


class CnnCompareResponse(BaseModel):
    results: List[CnnModelComparisonResult]


@router.get("/models", response_model=List[CnnModelInfo])
def list_cnn_models(request: Request) -> List[CnnModelInfo]:
    """Return all supported CNN models and whether their checkpoints are loaded/available."""
    registry = getattr(request.app.state, "cnn_registry", None)
    if registry is None:
        return []
    return [CnnModelInfo(**item) for item in registry.list_models()]


@router.post("/compare", response_model=CnnCompareResponse)
def compare_cnn_models(
    payload: CnnCompareRequest,
    request: Request,
) -> CnnCompareResponse:
    """Run a single dish photo through every available CNN model for side-by-side comparison."""
    registry = getattr(request.app.state, "cnn_registry", None)
    if registry is None:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="CNN model registry is not initialized.",
        )

    try:
        raw_results = registry.compare_all_from_source(
            image_source=payload.imageSource.strip(),
            top_k=payload.topK,
        )
    except RuntimeError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        ) from exc
    except Exception as exc:
        logger.warning("CNN multi-model comparison failed: %s", exc)
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Could not process the provided image for CNN comparison.",
        ) from exc

    return CnnCompareResponse(
        results=[
            CnnModelComparisonResult(
                modelId=r["modelId"],
                modelName=r["modelName"],
                weightsFile=r["weightsFile"],
                predictedClass=r["predictedClass"],
                confidence=r["confidence"],
                topPredictions=[CnnPredictionItem(**p) for p in r["topPredictions"]],
                inferenceMs=r["inferenceMs"],
            )
            for r in raw_results
        ]
    )
