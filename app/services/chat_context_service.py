from __future__ import annotations

from dataclasses import dataclass
from typing import Any, Literal
from uuid import UUID

from sqlalchemy.orm import Session

from app.models.models import (
    ChatMessage,
    ChatSession,
    DietaryRestriction,
    Recipe,
    UserRestriction,
    UserSavedRecipe,
)
from app.schemas.schemas import ActiveRestrictionContext, ChatPreferences


@dataclass
class ChatAdaptationContext:
    """Complete, DB-grounded context passed from the chat router to Gemini."""

    user_message: str
    language: Literal["tr", "en"]
    active_restrictions: list[ActiveRestrictionContext]
    recipe_context: dict[str, Any] | None
    cnn_metadata: dict[str, Any] | None
    preferences: ChatPreferences
    history: list[dict[str, Any]]


def _default_restriction_label(code: str, description: str | None, is_custom: bool) -> str:
    """Derive a clean human-readable label when no UI translation label is provided."""
    if is_custom:
        if description and description.strip():
            return description.strip()
        return code.removeprefix("custom_").replace("_", " ").strip()

    return code.replace("_", " ").strip().title()


def get_active_restrictions(
    db: Session,
    user_id: str,
    frontend_hints: list[ActiveRestrictionContext] | None = None,
) -> list[ActiveRestrictionContext]:
    """Fetch authoritative active restrictions (standard + custom_...) from PostgreSQL.

    PostgreSQL (`user_restrictions` joined with `dietary_restrictions`) is always the
    single source of truth. Optional `frontend_hints` are only used to enrich standard
    restriction codes with the user's currently localized UI display label.
    """
    hint_labels: dict[str, str] = {}
    if frontend_hints:
        for item in frontend_hints:
            if item.code and item.label and item.label.strip():
                hint_labels[item.code.strip()] = item.label.strip()

    rows = (
        db.query(
            DietaryRestriction.code,
            DietaryRestriction.i18n_key,
            DietaryRestriction.description,
        )
        .join(
            UserRestriction,
            UserRestriction.restriction_code == DietaryRestriction.code,
        )
        .filter(UserRestriction.user_id == user_id)
        .order_by(DietaryRestriction.code.asc())
        .all()
    )

    restrictions: list[ActiveRestrictionContext] = []
    for row in rows:
        is_custom = row.code.startswith("custom_")
        if is_custom:
            # For custom_... tags, DB description preserves the user's exact original text
            label = (row.description or "").strip() or hint_labels.get(row.code) or _default_restriction_label(
                row.code, row.description, True
            )
            norm_label = label.casefold()
            if "biber" in norm_label or "pepper" in norm_label:
                description = (
                    f"User-defined custom exclusion: {label}. "
                    "STRICTLY EXCLUDE ALL pepper varieties and peppercorn spices: "
                    "black pepper (karabiber), white/green peppercorns, red pepper/paprika/chili flakes "
                    "(kırmızı biber, pul biber, toz biber, isot), chili/hot peppers, "
                    "fresh bell/sweet/green/kapia peppers (yeşil/kapya/dolmalık biber), and pepper paste (biber salçası)."
                )
            else:
                description = (
                    f"User-defined custom exclusion: {label}. "
                    "Strictly exclude the exact item AND all dried, ground, powdered, spice, peppercorn, "
                    "paste, sauce, oil, or fresh culinary variants of it."
                )
        else:
            label = hint_labels.get(row.code) or _default_restriction_label(
                row.code, row.description, False
            )
            description = row.description

        restrictions.append(
            ActiveRestrictionContext(
                code=row.code,
                label=label,
                isCustom=is_custom,
                description=description,
            )
        )

    return restrictions


def _extract_recipe_hint(
    session: ChatSession,
    hidden_context: dict[str, Any] | None,
) -> tuple[str | None, str | None]:
    """Extract recipe ID and type from hiddenContext (new or legacy shape) or session."""
    recipe_id: str | None = None
    recipe_type: str | None = None

    if isinstance(hidden_context, dict):
        raw_id = hidden_context.get("recipeId") or hidden_context.get("id")
        raw_type = hidden_context.get("recipeType") or hidden_context.get("type")
        if isinstance(raw_id, str) and raw_id.strip():
            recipe_id = raw_id.strip()
        if isinstance(raw_type, str) and raw_type.strip():
            recipe_type = raw_type.strip().lower()

    if not recipe_id and session.target_recipe_id:
        recipe_id = session.target_recipe_id

    return recipe_id, recipe_type


def resolve_target_recipe_context(
    db: Session,
    user_id: str,
    session: ChatSession,
    hidden_context: dict[str, Any] | None,
) -> dict[str, Any] | None:
    """Load full catalog or saved recipe JSON from PostgreSQL when a recipe is referenced."""
    recipe_id, recipe_type = _extract_recipe_hint(session, hidden_context)
    if not recipe_id:
        return None

    # 1. Check user's saved recipes if explicitly marked as 'saved'
    if recipe_type == "saved":
        try:
            saved_uuid = UUID(recipe_id)
        except ValueError:
            saved_uuid = None

        if saved_uuid is not None:
            saved = (
                db.query(UserSavedRecipe)
                .filter(
                    UserSavedRecipe.id == saved_uuid,
                    UserSavedRecipe.user_id == user_id,
                )
                .first()
            )
            if saved:
                return {
                    "source": "saved_recipe",
                    "id": str(saved.id),
                    "title": saved.title,
                    "tagKeys": saved.tag_keys or [],
                    "appliedRestrictions": saved.applied_restrictions or [],
                    "recipeData": saved.adapted_recipe_json,
                }

    # 2. Check built-in catalog recipes ('granny' or 'classic')
    recipe = db.query(Recipe).filter(Recipe.id == recipe_id).first()
    if recipe:
        # Persist catalog link on the session so follow-up turns retain recipe context
        if not session.target_recipe_id:
            session.target_recipe_id = recipe.id

        return {
            "source": "catalog_recipe",
            "id": recipe.id,
            "titleKey": recipe.title_key,
            "recipeType": recipe.recipe_type,
            "tagKeys": recipe.tag_keys or [],
            "conflictingAllergens": recipe.conflicting_allergens or [],
            "recipeData": recipe.base_recipe_json,
        }

    return None


def get_recent_history(
    db: Session,
    session_id: UUID,
    max_messages: int = 6,
) -> list[dict[str, Any]]:
    """Fetch the most recent prior turns in chronological order for multi-turn context."""
    rows = (
        db.query(ChatMessage)
        .filter(ChatMessage.session_id == session_id)
        .order_by(ChatMessage.created_at.desc())
        .limit(max_messages)
        .all()
    )
    rows.reverse()

    history: list[dict[str, Any]] = []
    for msg in rows:
        entry: dict[str, Any] = {
            "sender": msg.sender,
            "text": msg.message_text,
        }
        if isinstance(msg.cnn_metadata, dict) and msg.cnn_metadata.get("predictedClass"):
            entry["cnnDetectedDish"] = msg.cnn_metadata["predictedClass"]
        if isinstance(msg.adaptation_data, dict):
            adapted = msg.adaptation_data.get("adaptedRecipe")
            if isinstance(adapted, dict) and adapted.get("title"):
                entry["adaptedRecipeTitle"] = adapted["title"]
            if msg.adaptation_data.get("safetyStatus"):
                entry["safetyStatus"] = msg.adaptation_data["safetyStatus"]
        history.append(entry)

    return history


def build_chat_adaptation_context(
    db: Session,
    user_id: str,
    session: ChatSession,
    user_message: str,
    language: Literal["tr", "en"],
    hidden_context: dict[str, Any] | None,
    cnn_metadata: dict[str, Any] | None,
    frontend_restrictions: list[ActiveRestrictionContext] | None = None,
    preferences: ChatPreferences | None = None,
    max_history: int = 6,
) -> ChatAdaptationContext:
    """Assemble the complete context object required for Gemini recipe adaptation."""
    active_restrictions = get_active_restrictions(
        db=db,
        user_id=user_id,
        frontend_hints=frontend_restrictions,
    )
    recipe_context = resolve_target_recipe_context(
        db=db,
        user_id=user_id,
        session=session,
        hidden_context=hidden_context,
    )
    history = get_recent_history(
        db=db,
        session_id=session.id,
        max_messages=max_history,
    )

    return ChatAdaptationContext(
        user_message=user_message,
        language=language,
        active_restrictions=active_restrictions,
        recipe_context=recipe_context,
        cnn_metadata=cnn_metadata,
        preferences=preferences or ChatPreferences(),
        history=history,
    )
