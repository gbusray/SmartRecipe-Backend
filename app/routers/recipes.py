from typing import List, Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.models import Recipe, UserSavedRecipe
from app.schemas.schemas import (
    RecipeResponse,
    SavedRecipeResponse,
    SaveRecipeRequest,
)

router = APIRouter(prefix="/api", tags=["Recipes"])

# Seeded developer user UUID from db/init/02_seed.sql
DEFAULT_USER_ID = "11111111-1111-1111-1111-111111111111"


def _to_recipe_response(recipe: Recipe) -> RecipeResponse:
    """Map a Recipe ORM instance to camelCase RecipeResponse."""
    return RecipeResponse(
        id=recipe.id,
        titleKey=recipe.title_key,
        recipeType=recipe.recipe_type,
        imageUrl=recipe.image_url,
        tagKeys=recipe.tag_keys or [],
        conflictingAllergens=recipe.conflicting_allergens or [],
        baseRecipeJson=recipe.base_recipe_json,
    )


def _to_saved_recipe_response(saved: UserSavedRecipe) -> SavedRecipeResponse:
    """Map a UserSavedRecipe ORM instance to camelCase SavedRecipeResponse."""
    return SavedRecipeResponse(
        id=saved.id,
        sourceRecipeId=saved.source_recipe_id,
        title=saved.title,
        imageUrl=saved.image_url,
        tagKeys=saved.tag_keys or [],
        adaptedRecipeJson=saved.adapted_recipe_json,
        appliedRestrictions=saved.applied_restrictions or [],
        createdAt=saved.created_at,
    )


@router.get("/recipes", response_model=List[RecipeResponse])
def list_recipes(
    recipe_type: Optional[str] = Query(
        default=None,
        description="Optional filter: 'granny' or 'classic'",
    ),
    db: Session = Depends(get_db),
) -> List[RecipeResponse]:
    """Return catalog recipes, optionally filtered by recipe_type."""
    query = db.query(Recipe)

    if recipe_type:
        normalized_type = recipe_type.strip().lower()
        if normalized_type not in {"granny", "classic"}:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid recipe_type. Must be 'granny' or 'classic'.",
            )
        query = query.filter(Recipe.recipe_type == normalized_type)

    recipes = query.order_by(Recipe.created_at.asc()).all()
    return [_to_recipe_response(item) for item in recipes]


@router.get("/recipes/{recipe_id}", response_model=RecipeResponse)
def get_recipe_detail(
    recipe_id: str,
    db: Session = Depends(get_db),
) -> RecipeResponse:
    """Return full details for a single catalog recipe by ID."""
    recipe = db.query(Recipe).filter(Recipe.id == recipe_id).first()
    if not recipe:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Recipe '{recipe_id}' not found.",
        )
    return _to_recipe_response(recipe)


@router.get("/saved-recipes", response_model=List[SavedRecipeResponse])
def list_saved_recipes(db: Session = Depends(get_db)) -> List[SavedRecipeResponse]:
    """Return all saved/adapted recipes for the current user."""
    saved_items = (
        db.query(UserSavedRecipe)
        .filter(UserSavedRecipe.user_id == DEFAULT_USER_ID)
        .order_by(UserSavedRecipe.created_at.desc())
        .all()
    )
    return [_to_saved_recipe_response(item) for item in saved_items]


@router.post(
    "/saved-recipes",
    response_model=SavedRecipeResponse,
    status_code=status.HTTP_201_CREATED,
)
def save_adapted_recipe(
    payload: SaveRecipeRequest,
    db: Session = Depends(get_db),
) -> SavedRecipeResponse:
    """Save an AI-adapted recipe into the user's personal vault."""
    valid_source_id = None
    if payload.sourceRecipeId:
        existing_recipe = (
            db.query(Recipe.id)
            .filter(Recipe.id == payload.sourceRecipeId)
            .first()
        )
        if existing_recipe:
            valid_source_id = payload.sourceRecipeId

    new_saved = UserSavedRecipe(
        user_id=DEFAULT_USER_ID,
        source_recipe_id=valid_source_id,
        title=payload.title,
        image_url=payload.imageUrl,
        tag_keys=payload.tagKeys,
        adapted_recipe_json=payload.adaptedRecipeJson,
        applied_restrictions=payload.appliedRestrictions,
    )
    db.add(new_saved)
    db.commit()
    db.refresh(new_saved)
    return _to_saved_recipe_response(new_saved)


@router.delete(
    "/saved-recipes/{saved_recipe_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_saved_recipe(
    saved_recipe_id: UUID,
    db: Session = Depends(get_db),
) -> None:
    """Delete a saved recipe from the user's personal vault."""
    saved_item = (
        db.query(UserSavedRecipe)
        .filter(
            UserSavedRecipe.id == saved_recipe_id,
            UserSavedRecipe.user_id == DEFAULT_USER_ID,
        )
        .first()
    )
    if not saved_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Saved recipe not found.",
        )

    db.delete(saved_item)
    db.commit()