from datetime import timedelta
import logging
import re
from typing import List, Literal
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Request, status
from pydantic import ValidationError
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import get_current_user
from app.models.models import ChatMessage, ChatSession, Recipe, User, utc_now
from app.schemas.schemas import (
    ChatMessageCreateRequest,
    ChatMessageResponse,
    ChatSessionCreateRequest,
    ChatSessionDetailResponse,
    ChatSessionResponse,
    ChatTurnResponse,
    RecipeAdaptationPayload,
)
from app.services.chat_context_service import (
    ChatAdaptationContext,
    build_chat_adaptation_context,
)
from app.services.llm_service import gemini_adaptation_service

logger = logging.getLogger(__name__)
router = APIRouter(prefix="/api/chat", tags=["Chat"])

# Cap stored sessions per user to keep PostgreSQL storage and query latency lean
MAX_SESSIONS_PER_USER = 10

_TR_DIACRITICS_RE = re.compile(r"[çğıİöşüÇĞÖŞÜ]")
_TR_ASCII_KEYWORDS = {
    "tarif", "tarifi", "tarifini", "yemek", "lutfen", "bana", "benim",
    "uyarla", "uygun", "guvenli", "glutensiz", "sutsuz", "tuzlu", "tatli",
    "kahvalti", "aksam", "ogle", "krep", "borek", "pogaca", "kofte", "corba",
    "nasil", "yapilir", "yapabilirim", "istiyorum", "oner", "onerir",
    "malzeme", "malzemeler", "yerine", "icin", "olsun", "ekle", "cikar",
    "azalt", "alerji", "diyet", "profil", "profilime", "merhaba", "selam",
    "tesekkur", "tesekkurler", "evet", "hayir", "veya", "bardak", "kasik",
    "seker", "sekersiz", "yumurta", "peynir", "domates", "nane", "tarcin",
    "firin", "pisirme", "pisir", "soda", "maden", "suyu", "kivam",
}
_EN_KEYWORDS = {
    "the", "please", "recipe", "adapt", "safe", "without", "instead",
    "make", "give", "suggest", "ingredients", "steps", "breakfast",
    "dinner", "lunch", "milk", "flour", "sugar", "cheese", "meatballs",
}


def _resolve_effective_language(
    message_text: str,
    requested_language: Literal["tr", "en"],
) -> Literal["tr", "en"]:
    """Auto-promote response language to Turkish when the user writes in Turkish."""
    text = (message_text or "").strip()
    if not text:
        return requested_language

    if _TR_DIACRITICS_RE.search(text):
        return "tr"

    tokens = re.findall(r"[a-z]+", text.lower())
    tr_hits = sum(1 for tok in tokens if tok in _TR_ASCII_KEYWORDS)
    en_hits = sum(1 for tok in tokens if tok in _EN_KEYWORDS)
    if tr_hits >= 2 or (tr_hits >= 1 and en_hits == 0):
        return "tr"

    return requested_language

def _parse_adaptation_data(raw_data: dict | None) -> RecipeAdaptationPayload | None:
    """Safely deserialize persisted JSONB adaptation_data without breaking legacy rows."""
    if not raw_data:
        return None
    try:
        return RecipeAdaptationPayload.model_validate(raw_data)
    except ValidationError as exc:
        logger.warning("Skipping malformed adaptation_data payload: %s", exc)
        return None


def _to_message_response(msg: ChatMessage) -> ChatMessageResponse:
    """Convert a ChatMessage ORM instance into camelCase ChatMessageResponse."""
    return ChatMessageResponse(
        id=msg.id,
        sessionId=msg.session_id,
        sender=msg.sender,
        messageText=msg.message_text,
        imageUrl=msg.image_url,
        hiddenContext=msg.hidden_context,
        cnnMetadata=msg.cnn_metadata,
        adaptationData=_parse_adaptation_data(msg.adaptation_data),
        createdAt=msg.created_at,
    )


def _to_session_response(session: ChatSession) -> ChatSessionResponse:
    """Convert a ChatSession ORM instance into ChatSessionResponse."""
    return ChatSessionResponse(
        id=session.id,
        title=session.title,
        targetRecipeId=session.target_recipe_id,
        createdAt=session.created_at,
        updatedAt=session.updated_at,
    )


def _get_user_session_or_404(db: Session, user_id: UUID, session_id: UUID) -> ChatSession:
    """Fetch a chat session belonging to the authenticated user or raise 404."""
    session = (
        db.query(ChatSession)
        .filter(
            ChatSession.id == session_id,
            ChatSession.user_id == user_id,
        )
        .first()
    )
    if not session:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Chat session not found.",
        )
    return session


def _prune_oldest_sessions(db: Session, user_id: UUID, max_keep: int) -> None:
    """Remove oldest sessions beyond max_keep so per-user history stays bounded."""
    user_sessions = (
        db.query(ChatSession)
        .filter(ChatSession.user_id == user_id)
        .order_by(ChatSession.updated_at.desc(), ChatSession.created_at.desc())
        .all()
    )
    overflow = user_sessions[max_keep:]
    for stale_session in overflow:
        db.delete(stale_session)


@router.get("/sessions", response_model=List[ChatSessionResponse])
def list_chat_sessions(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> List[ChatSessionResponse]:
    """Return all chat sessions belonging strictly to the authenticated user."""
    sessions = (
        db.query(ChatSession)
        .filter(ChatSession.user_id == current_user.id)
        .order_by(ChatSession.updated_at.desc())
        .limit(MAX_SESSIONS_PER_USER)
        .all()
    )
    return [_to_session_response(s) for s in sessions]


@router.post(
    "/sessions",
    response_model=ChatSessionResponse,
    status_code=status.HTTP_201_CREATED,
)
def create_chat_session(
    payload: ChatSessionCreateRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ChatSessionResponse:
    """Create a new chat thread scoped to the authenticated user."""
    valid_recipe_id = None
    if payload.targetRecipeId:
        existing_recipe = (
            db.query(Recipe.id)
            .filter(Recipe.id == payload.targetRecipeId)
            .first()
        )
        if existing_recipe:
            valid_recipe_id = payload.targetRecipeId

    new_session = ChatSession(
        user_id=current_user.id,
        title=payload.title.strip() or "New Recipe Chat",
        target_recipe_id=valid_recipe_id,
    )
    db.add(new_session)
    db.flush()

    # Keep at most MAX_SESSIONS_PER_USER sessions per user
    _prune_oldest_sessions(db, current_user.id, MAX_SESSIONS_PER_USER)

    db.commit()
    db.refresh(new_session)
    return _to_session_response(new_session)


@router.get("/sessions/{session_id}", response_model=ChatSessionDetailResponse)
def get_chat_session_detail(
    session_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ChatSessionDetailResponse:
    """Return a chat session along with its chronological message history."""
    session = _get_user_session_or_404(db, current_user.id, session_id)
    ordered_messages = sorted(session.messages, key=lambda m: m.created_at)

    return ChatSessionDetailResponse(
        id=session.id,
        title=session.title,
        targetRecipeId=session.target_recipe_id,
        createdAt=session.created_at,
        updatedAt=session.updated_at,
        messages=[_to_message_response(m) for m in ordered_messages],
    )


@router.post(
    "/sessions/{session_id}/messages",
    response_model=ChatTurnResponse,
    status_code=status.HTTP_201_CREATED,
)
def add_chat_message(
    session_id: UUID,
    payload: ChatMessageCreateRequest,
    request: Request,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> ChatTurnResponse:
    """Append a user message, run CNN + Gemini adaptation, and return both turns."""
    session = _get_user_session_or_404(db, current_user.id, session_id)

    normalized_sender = payload.sender.strip().lower()
    if normalized_sender not in {"user", "ai"}:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Sender must be 'user' or 'ai'.",
        )

    cnn_metadata = payload.cnnMetadata
    classifier = getattr(request.app.state, "cnn_registry", None) or getattr(
        request.app.state, "food_classifier", None
    )

    if normalized_sender == "user" and payload.imageUrl and classifier is not None:
        try:
            preferred_cnn_model = (
                payload.preferences.get("cnnModel")
                if isinstance(payload.preferences, dict)
                else getattr(payload.preferences, "cnnModel", None)
            )
            cnn_metadata = classifier.predict_from_source(
                payload.imageUrl,
                model_id=preferred_cnn_model,
            )
        except Exception as exc:
            logger.warning("CNN food classification failed; continuing without CNN metadata: %s", exc)

    adaptation_context: ChatAdaptationContext | None = None
    if normalized_sender == "user":
        effective_language = _resolve_effective_language(payload.messageText, payload.language)
        adaptation_context = build_chat_adaptation_context(
            db=db,
            user_id=str(current_user.id),
            session=session,
            user_message=payload.messageText,
            language=effective_language,
            hidden_context=payload.hiddenContext,
            cnn_metadata=cnn_metadata,
            frontend_restrictions=payload.activeRestrictions,
            preferences=payload.preferences,
        )

        # Keep the user's preferred_lang in sync with effective chat language
        if current_user.preferred_lang != effective_language:
            current_user.preferred_lang = effective_language

    user_created_at = utc_now()
    new_message = ChatMessage(
        session_id=session.id,
        sender=normalized_sender,
        message_text=payload.messageText,
        image_url=payload.imageUrl,
        hidden_context=payload.hiddenContext,
        cnn_metadata=cnn_metadata,
        created_at=user_created_at,
    )
    db.add(new_message)

    ai_message: ChatMessage | None = None
    if normalized_sender == "user" and adaptation_context is not None:
        adaptation_payload = gemini_adaptation_service.adapt(adaptation_context)
        ai_created_at = max(utc_now(), user_created_at + timedelta(milliseconds=1))
        ai_message = ChatMessage(
            session_id=session.id,
            sender="ai",
            message_text=adaptation_payload.summaryText,
            cnn_metadata=cnn_metadata,
            adaptation_data=adaptation_payload.model_dump(),
            created_at=ai_created_at,
        )
        db.add(ai_message)

    session.updated_at = utc_now()
    db.commit()
    db.refresh(new_message)
    if ai_message is not None:
        db.refresh(ai_message)

    return ChatTurnResponse(
        userMessage=_to_message_response(new_message),
        aiMessage=_to_message_response(ai_message) if ai_message is not None else None,
    )


@router.delete(
    "/sessions/{session_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_chat_session(
    session_id: UUID,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
) -> None:
    """Delete a chat session owned by the authenticated user."""
    session = _get_user_session_or_404(db, current_user.id, session_id)
    db.delete(session)
    db.commit()