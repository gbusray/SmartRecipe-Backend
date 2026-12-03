import re
from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.models import DietaryRestriction, User, UserRestriction
from app.schemas.schemas import (
    CustomRestrictionRequest,
    DietaryRestrictionItem,
    UpdateRestrictionsRequest,
    UserProfileResponse,
)

router = APIRouter(prefix="/api", tags=["User Profile"])

# Seeded developer user UUID from db/init/02_seed.sql
DEFAULT_USER_ID = "11111111-1111-1111-1111-111111111111"


def _get_user_or_404(db: Session, user_id: str) -> User:
    """Fetch a user record by ID or raise HTTP 404."""
    user = db.query(User).filter(User.id == user_id).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User profile not found.",
        )
    return user


def _build_profile_response(user: User) -> UserProfileResponse:
    """Serialize a User ORM instance into UserProfileResponse."""
    active_allergens = [item.restriction_code for item in user.restrictions]
    return UserProfileResponse(
        name=user.name,
        email=user.email,
        activeAllergens=active_allergens,
    )


def _validate_restriction_codes(db: Session, codes: List[str]) -> List[str]:
    """Deduplicate restriction codes and verify each code exists in lookup table."""
    unique_codes = list(dict.fromkeys(codes))
    if not unique_codes:
        return []

    valid_rows = (
        db.query(DietaryRestriction.code)
        .filter(DietaryRestriction.code.in_(unique_codes))
        .all()
    )
    valid_codes = {row.code for row in valid_rows}
    invalid_codes = [code for code in unique_codes if code not in valid_codes]

    if invalid_codes:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unsupported dietary restriction code(s): {', '.join(invalid_codes)}",
        )

    return unique_codes

def _slugify_custom_label(raw_label: str) -> str:
    """Convert user-entered tag text into a safe, deterministic restriction code."""
    normalized = raw_label.strip().lower()
    tr_map = str.maketrans("çğıöşü", "cgiosu")
    ascii_label = normalized.translate(tr_map)
    slug = re.sub(r"[^a-z0-9]+", "_", ascii_label).strip("_")
    if not slug:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Custom restriction label cannot be empty.",
        )
    return f"custom_{slug[:40]}"

@router.get("/dietary-restrictions", response_model=List[DietaryRestrictionItem])
def list_dietary_restrictions(db: Session = Depends(get_db)) -> List[DietaryRestrictionItem]:
    """Return all available dietary restrictions directly from PostgreSQL."""
    return db.query(DietaryRestriction).order_by(DietaryRestriction.code.asc()).all()

@router.get("/profile", response_model=UserProfileResponse)
def get_user_profile(db: Session = Depends(get_db)) -> UserProfileResponse:
    """Return the current user profile and active dietary restrictions."""
    user = _get_user_or_404(db, DEFAULT_USER_ID)
    return _build_profile_response(user)


@router.put("/profile/restrictions", response_model=UserProfileResponse)
def update_user_restrictions(
    payload: UpdateRestrictionsRequest,
    db: Session = Depends(get_db),
) -> UserProfileResponse:
    """Replace active dietary restrictions for the user in PostgreSQL."""
    user = _get_user_or_404(db, DEFAULT_USER_ID)
    validated_codes = _validate_restriction_codes(db, payload.activeAllergens)

    # Clear existing selections and insert validated codes atomically
    db.query(UserRestriction).filter(UserRestriction.user_id == user.id).delete()
    for code in validated_codes:
        db.add(UserRestriction(user_id=user.id, restriction_code=code))

    db.commit()
    db.refresh(user)
    return _build_profile_response(user)

@router.post("/profile/restrictions/custom", response_model=DietaryRestrictionItem)
def create_custom_restriction(
    payload: CustomRestrictionRequest,
    db: Session = Depends(get_db),
) -> DietaryRestrictionItem:
    """Create a custom restriction tag in dietary_restrictions if not already present."""
    clean_label = payload.label.strip()
    code = _slugify_custom_label(clean_label)

    existing = db.query(DietaryRestriction).filter(DietaryRestriction.code == code).first()
    if existing:
        return existing

    # Store custom tag with ALLERGENS.OTHER key and readable label in description
    new_item = DietaryRestriction(
        code=code,
        i18n_key=f"ALLERGENS.CUSTOM_{code.upper()}",
        description=clean_label,
    )
    db.add(new_item)
    db.commit()
    db.refresh(new_item)
    return new_item