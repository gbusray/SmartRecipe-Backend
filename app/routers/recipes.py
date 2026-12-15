from typing import List, Optional
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user
from app.models.models import Recipe, User, UserSavedRecipe
from app.schemas.schemas import (
    RecipeResponse,
    SavedRecipeResponse,
    SaveRecipeRequest,
    UpdateSavedRecipeRequest,
)

router = APIRouter(prefix="/api", tags=["Recipes"])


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
        description="Optional filter: 'granny', 'home_legends', or 'classic'",
    ),
    db: Session = Depends(get_db),
) -> List[RecipeResponse]:
    """Return catalog recipes, optionally filtered by recipe_type."""
    query = db.query(Recipe)

    if recipe_type:
        normalized_type = recipe_type.strip().lower()
        if normalized_type not in {"granny", "classic", "home_legends"}:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Invalid recipe_type. Must be 'granny', 'home_legends', or 'classic'.",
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
def list_saved_recipes(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> List[SavedRecipeResponse]:
    """Return all saved/adapted recipes for the authenticated user."""
    saved_items = (
        db.query(UserSavedRecipe)
        .filter(UserSavedRecipe.user_id == current_user.id)
        .order_by(UserSavedRecipe.created_at.desc())
        .all()
    )
    return [_to_saved_recipe_response(item) for item in saved_items]


@router.get("/saved-recipes/{saved_recipe_id}", response_model=SavedRecipeResponse)
def get_saved_recipe_detail(
    saved_recipe_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> SavedRecipeResponse:
    """Return full details for a single saved recipe belonging to the authenticated user."""
    saved_item = (
        db.query(UserSavedRecipe)
        .filter(
            UserSavedRecipe.id == saved_recipe_id,
            UserSavedRecipe.user_id == current_user.id,
        )
        .first()
    )
    if not saved_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Saved recipe not found.",
        )
    return _to_saved_recipe_response(saved_item)


@router.post(
    "/saved-recipes",
    response_model=SavedRecipeResponse,
    status_code=status.HTTP_201_CREATED,
)
def save_adapted_recipe(
    payload: SaveRecipeRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> SavedRecipeResponse:
    """Save an AI-adapted recipe into the authenticated user's personal vault."""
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
        user_id=current_user.id,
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


@router.patch("/saved-recipes/{saved_recipe_id}", response_model=SavedRecipeResponse)
def update_saved_recipe(
    saved_recipe_id: UUID,
    payload: UpdateSavedRecipeRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> SavedRecipeResponse:
    """Update a saved recipe's cover image or title for the authenticated user."""
    saved_item = (
        db.query(UserSavedRecipe)
        .filter(
            UserSavedRecipe.id == saved_recipe_id,
            UserSavedRecipe.user_id == current_user.id,
        )
        .first()
    )
    if not saved_item:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Saved recipe not found.",
        )

    if payload.imageUrl is not None:
        cleaned_url = payload.imageUrl.strip()
        if not cleaned_url:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Image URL cannot be empty.",
            )
        saved_item.image_url = cleaned_url

    if payload.title is not None:
        cleaned_title = payload.title.strip()
        if len(cleaned_title) < 2:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Title must be at least 2 characters long.",
            )
        saved_item.title = cleaned_title

    db.commit()
    db.refresh(saved_item)
    return _to_saved_recipe_response(saved_item)


@router.delete(
    "/saved-recipes/{saved_recipe_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_saved_recipe(
    saved_recipe_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> None:
    """Delete a saved recipe from the authenticated user's personal vault."""
    saved_item = (
        db.query(UserSavedRecipe)
        .filter(
            UserSavedRecipe.id == saved_recipe_id,
            UserSavedRecipe.user_id == current_user.id,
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