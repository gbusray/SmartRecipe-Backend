from __future__ import annotations

from datetime import timedelta
import logging
import secrets
from typing import List

from fastapi import APIRouter, Depends, HTTPException, status
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.database import get_db
from app.core.security import (
    create_access_token,
    get_current_user,
    hash_password,
    verify_password,
)
from app.routers.users import get_or_create_user_custom_restriction
from app.services.email_service import send_password_reset_email
from app.models.models import (
    DietaryRestriction,
    PasswordResetToken,
    User,
    UserRestriction,
    utc_now,
)
from app.schemas.schemas import (
    AuthResponse,
    ChangePasswordRequest,
    ForgotPasswordRequest,
    ForgotPasswordResponse,
    GoogleAuthRequest,
    LoginRequest,
    MessageResponse,
    RegisterRequest,
    ResetPasswordRequest,
    UserProfileResponse,
)

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/auth", tags=["Authentication"])

RESET_CODE_TTL_MINUTES = 15


def _build_profile_response(user: User) -> UserProfileResponse:
    """Serialize a User ORM instance into UserProfileResponse."""
    return UserProfileResponse(
        id=user.id,
        name=user.name,
        email=user.email,
        avatarUrl=user.avatar_url,
        hasPassword=bool(user.has_password),
        activeAllergens=[item.restriction_code for item in user.restrictions],
    )


def _filter_valid_restriction_codes(db: Session, raw_codes: List[str]) -> List[str]:
    """Keep deduplicated valid restriction codes from dietary_restrictions (excluding 'other')."""
    unique_codes = [c.strip() for c in dict.fromkeys(raw_codes) if c and c.strip() and c.strip().lower() != "other"]
    if not unique_codes:
        return []

    valid_rows = (
        db.query(DietaryRestriction.code)
        .filter(DietaryRestriction.code.in_(unique_codes))
        .all()
    )
    valid_set = {row.code for row in valid_rows}
    return [code for code in unique_codes if code in valid_set]


@router.post(
    "/register",
    response_model=AuthResponse,
    status_code=status.HTTP_201_CREATED,
)
def register_user(
    payload: RegisterRequest,
    db: Session = Depends(get_db),
) -> AuthResponse:
    """Create a new user account with bcrypt-hashed password and initial dietary profile."""
    normalized_email = payload.email.strip().lower()
    existing = db.query(User).filter(User.email == normalized_email).first()
    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists.",
        )

    clean_name = payload.name.strip()
    if len(clean_name) < 2:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Name must be at least 2 characters long.",
        )

    new_user = User(
        name=clean_name,
        email=normalized_email,
        password_hash=hash_password(payload.password),
        preferred_lang="tr",
    )
    db.add(new_user)
    db.flush()

    valid_codes = _filter_valid_restriction_codes(db, payload.activeAllergens)
    attached_codes: set[str] = set()
    for code in valid_codes:
        # Only allow standard codes via activeAllergens on registration
        if not code.startswith("custom_"):
            db.add(UserRestriction(user_id=new_user.id, restriction_code=code))
            attached_codes.add(code)

    # Create and attach any user-defined custom tags strictly scoped to this new user
    for raw_label in payload.customRestrictions:
        if raw_label and raw_label.strip():
            custom_item = get_or_create_user_custom_restriction(db, new_user.id, raw_label)
            if custom_item.code not in attached_codes:
                db.add(UserRestriction(user_id=new_user.id, restriction_code=custom_item.code))
                attached_codes.add(custom_item.code)

    db.commit()
    db.refresh(new_user)

    token = create_access_token(new_user.id, new_user.email)
    return AuthResponse(
        accessToken=token,
        user=_build_profile_response(new_user),
    )


@router.post("/login", response_model=AuthResponse)
def login_user(
    payload: LoginRequest,
    db: Session = Depends(get_db),
) -> AuthResponse:
    """Authenticate an existing user with email and password and issue a JWT."""
    normalized_email = payload.email.strip().lower()
    user = db.query(User).filter(User.email == normalized_email).first()

    if not user or not verify_password(payload.password, user.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password.",
        )

    token = create_access_token(user.id, user.email)
    return AuthResponse(
        accessToken=token,
        user=_build_profile_response(user),
    )


@router.post("/google", response_model=AuthResponse)
def google_auth(
    payload: GoogleAuthRequest,
    db: Session = Depends(get_db),
) -> AuthResponse:
    """Verify a Google Identity Services ID token and sign in or auto-register the user."""
    if not settings.google_client_id:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Google Sign-In is not configured on the server.",
        )

    try:
        id_info = google_id_token.verify_oauth2_token(
            payload.idToken,
            google_requests.Request(),
            settings.google_client_id,
        )
    except ValueError as exc:
        logger.warning("Invalid Google ID token: %s", exc)
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired Google credential.",
        ) from exc

    if not id_info.get("email_verified"):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Google account email is not verified.",
        )

    normalized_email = str(id_info.get("email", "")).strip().lower()
    if not normalized_email:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Google account did not return an email address.",
        )

    picture_url = str(id_info.get("picture") or "").strip() or None
    user = db.query(User).filter(User.email == normalized_email).first()
    if not user:
        raw_name = str(id_info.get("name") or normalized_email.split("@")[0]).strip()
        clean_name = raw_name[:100] if len(raw_name) >= 2 else "SmartRecipe User"
        # Generate an unguessable random password hash for Google-provisioned accounts
        user = User(
            name=clean_name,
            email=normalized_email,
            password_hash=hash_password(secrets.token_urlsafe(32)),
            has_password=False,
            avatar_url=picture_url,
            preferred_lang="tr",
        )
        db.add(user)
        db.commit()
        db.refresh(user)
    elif picture_url and user.avatar_url != picture_url:
        user.avatar_url = picture_url
        db.commit()
        db.refresh(user)

    token = create_access_token(user.id, user.email)
    return AuthResponse(
        accessToken=token,
        user=_build_profile_response(user),
    )


@router.put("/change-password", response_model=MessageResponse)
def change_password(
    payload: ChangePasswordRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> MessageResponse:
    """Allow an authenticated user to create (for Google-only accounts) or change their password."""
    if current_user.has_password:
        if not payload.currentPassword or not verify_password(
            payload.currentPassword, current_user.password_hash
        ):
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Current password is incorrect.",
            )
        if payload.newPassword == payload.currentPassword:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="New password must be different from the current password.",
            )

    current_user.password_hash = hash_password(payload.newPassword)
    current_user.has_password = True
    current_user.updated_at = utc_now()
    db.commit()

    return MessageResponse(message="Password updated successfully.")


@router.post("/forgot-password", response_model=ForgotPasswordResponse)
def forgot_password(
    payload: ForgotPasswordRequest,
    db: Session = Depends(get_db),
) -> ForgotPasswordResponse:
    """Generate a 15-minute single-use 6-digit password reset code for the requested email."""
    normalized_email = payload.email.strip().lower()
    user = db.query(User).filter(User.email == normalized_email).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No account found with this email address.",
        )

    now = utc_now()
    # Invalidate any previously issued unused reset codes for this user
    (
        db.query(PasswordResetToken)
        .filter(
            PasswordResetToken.user_id == user.id,
            PasswordResetToken.used_at.is_(None),
        )
        .update({"used_at": now})
    )

    reset_code = f"{secrets.randbelow(900000) + 100000:06d}"
    token_row = PasswordResetToken(
        user_id=user.id,
        code_hash=hash_password(reset_code),
        expires_at=now + timedelta(minutes=RESET_CODE_TTL_MINUTES),
    )
    db.add(token_row)
    db.commit()

    logger.info("Issued password reset code for %s (expires in %d min)", normalized_email, RESET_CODE_TTL_MINUTES)

    if settings.is_smtp_configured:
        try:
            send_password_reset_email(
                to_email=normalized_email,
                reset_code=reset_code,
                expires_in_minutes=RESET_CODE_TTL_MINUTES,
            )
        except Exception as exc:
            logger.exception("Failed to send password reset email to %s: %s", normalized_email, exc)
            raise HTTPException(
                status_code=status.HTTP_502_BAD_GATEWAY,
                detail="Could not send reset email right now. Please try again shortly.",
            ) from exc
    elif settings.is_production:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Email delivery is not configured yet. Please sign in with Google.",
        )

    return ForgotPasswordResponse(
        message="Password reset code sent.",
        expiresInMinutes=RESET_CODE_TTL_MINUTES,
        devResetCode=None if (settings.is_production or settings.is_smtp_configured) else reset_code,
    )


@router.post("/reset-password", response_model=MessageResponse)
def reset_password(
    payload: ResetPasswordRequest,
    db: Session = Depends(get_db),
) -> MessageResponse:
    """Verify the 6-digit reset code and update the user's password."""
    normalized_email = payload.email.strip().lower()
    user = db.query(User).filter(User.email == normalized_email).first()
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="No account found with this email address.",
        )

    now = utc_now()
    latest_token = (
        db.query(PasswordResetToken)
        .filter(
            PasswordResetToken.user_id == user.id,
            PasswordResetToken.used_at.is_(None),
            PasswordResetToken.expires_at >= now,
        )
        .order_by(PasswordResetToken.created_at.desc())
        .first()
    )

    clean_code = payload.resetCode.strip()
    if not latest_token or not verify_password(clean_code, latest_token.code_hash):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired reset code.",
        )

    user.password_hash = hash_password(payload.newPassword)
    user.has_password = True
    user.updated_at = now
    latest_token.used_at = now
    db.commit()

    return MessageResponse(message="Password has been reset successfully. You can now sign in.")
