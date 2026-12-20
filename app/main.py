from contextlib import asynccontextmanager
import logging
from pathlib import Path

from fastapi import FastAPI, Depends
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import engine, get_db
from app.core.security import hash_password
from app.routers import auth, chat, cnn, recipes, users
from app.services.cnn_service import FoodCNNRegistry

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
    """Initialize the multi-model Food-101 CNN registry once on application startup."""
    registry = FoodCNNRegistry(
        models_dir=[Path("app/models"), Path("models")],
        class_names=FOOD_101_CLASSES,
    )
    app.state.cnn_registry = registry
    app.state.food_classifier = registry

    available = [m["id"] for m in registry.list_models() if m["available"]]
    if available:
        logger.info("CNN registry ready with checkpoints: %s", ", ".join(available))
    else:
        logger.warning("No Food-101 CNN checkpoints found; running without CNN classification")

    # Ensure existing PostgreSQL volumes receive Phase 1 schema & lookup updates idempotently
    try:
        with engine.begin() as conn:
            conn.execute(
                text(
                    "ALTER TABLE users "
                    "ADD COLUMN IF NOT EXISTS avatar_url TEXT"
                )
            )
            conn.execute(
                text(
                    "ALTER TABLE users "
                    "ADD COLUMN IF NOT EXISTS has_password BOOLEAN NOT NULL DEFAULT TRUE"
                )
            )
            conn.execute(
                text(
                    "ALTER TABLE chat_messages "
                    "ADD COLUMN IF NOT EXISTS adaptation_data JSONB"
                )
            )
            conn.execute(
                text(
                    "INSERT INTO dietary_restrictions (code, i18n_key, description) "
                    "VALUES "
                    "("
                    "  'no_milk_cheese_ok', "
                    "  'ALLERGENS.NO_MILK_CHEESE_OK', "
                    "  'Excludes all dairy products (milk, yogurt, cream, butter, kefir), while cheese and cheese derivatives are tolerated and allowed.'"
                    "), "
                    "("
                    "  'no_pork', "
                    "  'ALLERGENS.NO_PORK', "
                    "  'Excludes pork and all pork derivatives (bacon, ham, pancetta, prosciutto, lard, pork gelatin).'"
                    "), "
                    "("
                    "  'no_alcohol', "
                    "  'ALLERGENS.NO_ALCOHOL', "
                    "  'Excludes all alcoholic beverages and cooking alcohols (wine, beer, rum, liqueur, mirin, alcohol-based extracts).'"
                    "), "
                    "("
                    "  'no_pepper', "
                    "  'ALLERGENS.NO_PEPPER', "
                    "  'Excludes all peppers and peppercorn spices: black pepper (karabiber), white/green peppercorns, red/paprika/chili pepper (kırmızı/pul/toz biber), and fresh bell/hot peppers.'"
                    ") "
                    "ON CONFLICT (code) DO UPDATE SET "
                    "  i18n_key = EXCLUDED.i18n_key, "
                    "  description = EXCLUDED.description"
                )
            )
            conn.execute(
                text(
                    "CREATE TABLE IF NOT EXISTS password_reset_tokens ("
                    "  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),"
                    "  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,"
                    "  code_hash VARCHAR(255) NOT NULL,"
                    "  expires_at TIMESTAMPTZ NOT NULL,"
                    "  used_at TIMESTAMPTZ,"
                    "  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP"
                    ")"
                )
            )
            conn.execute(
                text(
                    "CREATE INDEX IF NOT EXISTS idx_password_reset_user "
                    "ON password_reset_tokens(user_id, created_at DESC)"
                )
            )
            # Upgrade placeholder bcrypt hash on the seeded dev account if still unchanged
            placeholder_hash = "$2b$12$KIX/x8p2vL9zQ1wR5tY8uO.7kM3nJ6pL2wQ9xR4vT1yU8iO0pA2eC"
            conn.execute(
                text(
                    "UPDATE users SET password_hash = :real_hash "
                    "WHERE email = 'gevherbusra@smartrecipe.app' AND password_hash = :placeholder"
                ),
                {
                    "real_hash": hash_password("SmartRecipe2026!"),
                    "placeholder": placeholder_hash,
                },
            )
            classic_seed_path = Path("db/init/07_classic_recipes_catalog.sql")
            if classic_seed_path.exists():
                conn.execute(text(classic_seed_path.read_text(encoding="utf-8")))
            custom_scope_path = Path("db/init/08_scope_custom_restrictions_per_user.sql")
            if custom_scope_path.exists():
                conn.execute(text(custom_scope_path.read_text(encoding="utf-8")))
            home_legends_path = Path("db/init/09_add_home_legends_recipe_type.sql")
            if home_legends_path.exists():
                conn.execute(text(home_legends_path.read_text(encoding="utf-8")))
            home_legends_seed_path = Path("db/init/10_home_legends_recipes_catalog.sql")
            if home_legends_seed_path.exists():
                conn.execute(text(home_legends_seed_path.read_text(encoding="utf-8")))
    except Exception as exc:
        logger.warning("Skipped startup schema/lookup check: %s", exc)

    yield

    
app = FastAPI(
    title="SmartRecipeAssistant API",
    description="Backend API integrating EfficientNet-B1 CNN inference, LLM dietary adaptation, and PostgreSQL.",
    version="1.0.0",
    lifespan=lifespan,
    docs_url=None if settings.is_production else "/docs",
    redoc_url=None if settings.is_production else "/redoc",
    openapi_url=None if settings.is_production else "/openapi.json",
)

# Allow configured Angular origins (local dev + Cloudflare Pages custom domains)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.allowed_origins,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "Accept", "Accept-Language"],
)

app.include_router(auth.router)
app.include_router(users.router)
app.include_router(recipes.router)
app.include_router(chat.router)
app.include_router(cnn.router)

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
        available_models = [
            m["id"]
            for m in app.state.cnn_registry.list_models()
            if m["available"]
        ]
        return {
            "status": "healthy",
            "database": "connected",
            "model_loaded": len(available_models) > 0,
            "available_models": available_models,
            "llm_configured": bool(settings.gemini_api_key),
            "llm_model": settings.gemini_model,
            "service": "SmartRecipeAssistant API",
        }
    except Exception as exc:
        return {
            "status": "unhealthy",
            "database": "error",
            "detail": str(exc),
        }