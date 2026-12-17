import re
from typing import List
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import and_, not_, or_
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user, get_optional_current_user
from app.models.models import DietaryRestriction, User, UserRestriction, utc_now
from app.schemas.schemas import (
    CustomRestrictionRequest,
    DietaryRestrictionItem,
    UpdateProfileRequest,
    UpdateRestrictionsRequest,
    UserProfileResponse,
)

router = APIRouter(prefix="/api", tags=["User Profile"])


def _build_profile_response(user: User) -> UserProfileResponse:
    """Serialize a User ORM instance into UserProfileResponse."""
    active_allergens = [item.restriction_code for item in user.restrictions]
    return UserProfileResponse(
        id=user.id,
        name=user.name,
        email=user.email,
        avatarUrl=user.avatar_url,
        hasPassword=bool(user.has_password),
        activeAllergens=active_allergens,
    )


def _slugify_custom_label(raw_label: str, user_id: UUID) -> str:
    """Convert user-entered tag text into a per-user deterministic restriction code."""
    normalized = raw_label.strip().lower()
    tr_map = str.maketrans("çğıöşü", "cgiosu")
    ascii_label = normalized.translate(tr_map)
    slug = re.sub(r"[^a-z0-9]+", "_", ascii_label).strip("_")
    if not slug:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Custom restriction label cannot be empty.",
        )
    owner_prefix = str(user_id).replace("-", "")[:8]
    return f"custom_{owner_prefix}_{slug[:32]}"


def get_or_create_user_custom_restriction(
    db: Session,
    user_id: UUID,
    raw_label: str,
) -> DietaryRestriction:
    """Create (or return existing) user-owned custom restriction tag."""
    clean_label = raw_label.strip()
    code = _slugify_custom_label(clean_label, user_id)

    existing = (
        db.query(DietaryRestriction)
        .filter(
            DietaryRestriction.code == code,
            DietaryRestriction.created_by_user_id == user_id,
        )
        .first()
    )
    if existing:
        return existing

    new_item = DietaryRestriction(
        code=code,
        i18n_key=f"ALLERGENS.CUSTOM_{code.upper()}",
        description=clean_label,
        created_by_user_id=user_id,
    )
    db.add(new_item)
    db.flush()
    return new_item


def _validate_restriction_codes_for_user(
    db: Session,
    user_id: UUID,
    codes: List[str],
) -> List[str]:
    """Verify codes exist and any custom_... codes belong strictly to the current user."""
    unique_codes = list(dict.fromkeys(codes))
    if not unique_codes:
        return []

    rows = (
        db.query(DietaryRestriction.code, DietaryRestriction.created_by_user_id)
        .filter(DietaryRestriction.code.in_(unique_codes))
        .all()
    )
    allowed_codes = {
        row.code
        for row in rows
        if (row.created_by_user_id is None and not row.code.startswith("custom_"))
        or row.created_by_user_id == user_id
    }
    invalid_codes = [code for code in unique_codes if code not in allowed_codes]

    if invalid_codes:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unsupported dietary restriction code(s): {', '.join(invalid_codes)}",
        )

    return unique_codes


@router.get("/dietary-restrictions", response_model=List[DietaryRestrictionItem])
def list_dietary_restrictions(
    current_user: User | None = Depends(get_optional_current_user),
    db: Session = Depends(get_db),
) -> List[DietaryRestrictionItem]:
    """Return standard dietary restrictions plus only the authenticated user's custom tags."""
    standard_filter = and_(
        DietaryRestriction.created_by_user_id.is_(None),
        not_(DietaryRestriction.code.like("custom_%")),
    )

    if current_user is not None:
        query_filter = or_(
            standard_filter,
            DietaryRestriction.created_by_user_id == current_user.id,
        )
    else:
        query_filter = standard_filter

    return (
        db.query(DietaryRestriction)
        .filter(query_filter)
        .order_by(DietaryRestriction.code.asc())
        .all()
    )


@router.get("/profile", response_model=UserProfileResponse)
def get_user_profile(
    current_user: User = Depends(get_current_user),
) -> UserProfileResponse:
    """Return the authenticated user's profile and active dietary restrictions."""
    return _build_profile_response(current_user)


@router.put("/profile", response_model=UserProfileResponse)
def update_user_profile(
    payload: UpdateProfileRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UserProfileResponse:
    """Update the authenticated user's display name and email address."""
    clean_name = payload.name.strip()
    normalized_email = payload.email.strip().lower()

    if len(clean_name) < 2:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Name must be at least 2 characters long.",
        )

    if normalized_email != current_user.email:
        conflict = (
            db.query(User.id)
            .filter(User.email == normalized_email, User.id != current_user.id)
            .first()
        )
        if conflict:
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="This email address is already in use by another account.",
            )
        current_user.email = normalized_email

    current_user.name = clean_name
    current_user.updated_at = utc_now()
    db.commit()
    db.refresh(current_user)
    return _build_profile_response(current_user)


@router.put("/profile/restrictions", response_model=UserProfileResponse)
def update_user_restrictions(
    payload: UpdateRestrictionsRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> UserProfileResponse:
    """Replace active dietary restrictions for the authenticated user in PostgreSQL."""
    validated_codes = _validate_restriction_codes_for_user(
        db, current_user.id, payload.activeAllergens
    )

    db.query(UserRestriction).filter(UserRestriction.user_id == current_user.id).delete()
    for code in validated_codes:
        db.add(UserRestriction(user_id=current_user.id, restriction_code=code))

    db.commit()
    db.refresh(current_user)
    return _build_profile_response(current_user)


@router.post("/profile/restrictions/custom", response_model=DietaryRestrictionItem)
def create_custom_restriction(
    payload: CustomRestrictionRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> DietaryRestrictionItem:
    """Create a custom restriction tag strictly owned by the authenticated user."""
    item = get_or_create_user_custom_restriction(db, current_user.id, payload.label)
    db.commit()
    db.refresh(item)
    return item
