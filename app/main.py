from contextlib import asynccontextmanager
import logging
from pathlib import Path

from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.routers import chat, recipes, users
from app.services.cnn_service import EfficientNetFoodClassifier

logger = logging.getLogger(__name__)

# Replace with your exact 101 Food-101 class names in training order
FOOD_101_CLASSES: list[str] = [
    "apple_pie", "baby_back_ribs", "baklava", "beef_carpaccio", "beef_tartare",
    "beet_salad", "beignets", "bibimbap", "bread_pudding", "breakfast_burrito",
    "bruschetta", "caesar_salad", "cannoli", "caprese_salad", "carrot_cake",
    "ceviche", "cheesecake", "cheese_plate", "chicken_curry", "chicken_quesadilla",
    "chicken_wings", "chocolate_cake", "chocolate_mousse", "churros", "clam_chowder",
    "club_sandwich", "crab_cakes", "creme_brulee", "croque_madame", "cup_cakes",
    "deviled_eggs", "donuts", "dumplings", "edamame", "eggs_benedict",
    "escargots", "falafel", "filet_mignon", "fish_and_chips", "foie_gras",
    "french_fries", "french_onion_soup", "french_toast", "fried_calamari",
    "fried_rice", "frozen_yogurt", "garlic_bread", "gnocchi", "greek_salad",
    "grilled_cheese_sandwich", "grilled_salmon", "guacamole", "gyoza", "hamburger",
    "hot_and_sour_soup", "hot_dog", "huevos_rancheros", "hummus", "ice_cream",
    "lasagna", "lobster_bisque", "lobster_roll_sandwich", "macaroni_and_cheese",
    "macarons", "miso_soup", "mussels", "nachos", "omelette", "onion_rings",
    "oysters", "pad_thai", "paella", "pancakes", "panna_cotta", "peking_duck",
    "pho", "pizza", "pork_chop", "poutine", "prime_rib", "pulled_pork_sandwich",
    "ramen", "ravioli", "red_velvet_cake", "risotto", "samosa", "sashimi",
    "scallops", "seaweed_salad", "shrimp_and_grits", "spaghetti_bolognese",
    "spaghetti_carbonara", "spring_rolls", "steak", "strawberry_shortcake",
    "sushi", "tacos", "takoyaki", "tiramisu", "tuna_tartare", "waffles",
]


@asynccontextmanager
async def lifespan(app: FastAPI):
    """Load the fine-tuned EfficientNet-B1 model once on application startup."""
    candidate_paths = [
        Path("app/models/efficientnet_b1_food101.pth"),
        Path("models/efficientnet_b1_food101.pth"),
    ]
    weights_path = next((p for p in candidate_paths if p.exists()), candidate_paths[0])
    app.state.food_classifier = None

    if weights_path.exists():
        try:
            app.state.food_classifier = EfficientNetFoodClassifier(
                weights_path=weights_path,
                class_names=FOOD_101_CLASSES,
                image_size=240,
            )
            logger.info("Loaded EfficientNet-B1 checkpoint from %s", weights_path)
        except Exception as exc:
            logger.exception("Failed to load EfficientNet-B1 checkpoint: %s", exc)
    else:
        logger.warning("EfficientNet-B1 weights not found at %s; running in stub mode", weights_path)

    yield

    
app = FastAPI(
    title="SmartRecipeAssistant API",
    description="Backend API integrating EfficientNet-B1 CNN inference, LLM dietary adaptation, and PostgreSQL.",
    version="1.0.0",
    lifespan=lifespan,
)

# Allow Angular frontend (localhost:4200) to communicate with FastAPI
app.add_middleware(
    CORSMiddleware,
    allow_origins=[settings.frontend_origin],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(users.router)
app.include_router(recipes.router)
app.include_router(chat.router)

@app.get("/", tags=["System"])
def root() -> dict:
    """Return a basic welcome payload for the API root URL."""
    return {
        "message": "Welcome to SmartRecipeAssistant API",
        "docs_url": "http://127.0.0.1:8000/docs",
    }

@app.get("/health", tags=["System"])
def health_check(db: Session = Depends(get_db)) -> dict:
    """Verifies API responsiveness and active PostgreSQL connection."""
    try:
        db.execute(text("SELECT 1"))
        return {
            "status": "healthy",
            "database": "connected",
            "model_loaded": app.state.food_classifier is not None,
            "service": "SmartRecipeAssistant API",
        }
    except Exception as exc:
        return {
            "status": "unhealthy",
            "database": "error",
            "detail": str(exc),
        }