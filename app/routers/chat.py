from typing import Any, List
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, Request, status
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.models import ChatMessage, ChatSession, DietaryRestriction, Recipe, UserRestriction, utc_now
from app.schemas.schemas import (
    ChatMessageCreateRequest,
    ChatMessageResponse,
    ChatSessionCreateRequest,
    ChatSessionDetailResponse,
    ChatSessionResponse,
)

router = APIRouter(prefix="/api/chat", tags=["Chat"])

# Seeded developer user UUID from db/init/02_seed.sql
DEFAULT_USER_ID = "11111111-1111-1111-1111-111111111111"

# Cap stored sessions per user to keep PostgreSQL storage and query latency lean
MAX_SESSIONS_PER_USER = 10

def _get_active_restriction_keys(db: Session, user_id: str) -> list[str]:
    """Fetch active dietary restriction keys for the given user."""
    rows = (
        db.query(DietaryRestriction.code)
        .join(UserRestriction, UserRestriction.restriction_code == DietaryRestriction.code)
        .filter(UserRestriction.user_id == user_id)
        .all()
    )
    return [row.code for row in rows]

def _build_food_aware_response(
    user_text: str,
    cnn_result: dict[str, Any] | None,
    active_restrictions: list[str],
) -> str:
    """Generate a response grounded in the detected Food-101 dish and user restrictions."""
    restrictions_label = (
        ", ".join(active_restrictions) if active_restrictions else "no active restrictions"
    )

    if cnn_result:
        dish = cnn_result["predictedClass"].replace("_", " ")
        confidence_pct = round(cnn_result["confidence"] * 100, 1)
        prompt_note = f" Your note: '{user_text.strip()}'." if user_text.strip() else ""
        return (
            f"I detected **{dish}** ({confidence_pct}% confidence).{prompt_note} "
            f"Checking against your dietary profile ({restrictions_label}) to adapt ingredients and steps safely."
        )

    return (
        f"Received your request regarding your dietary profile ({restrictions_label}). "
        f"Share a meal photo or dish name to get tailored adaptation steps."
    )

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


def _get_user_session_or_404(db: Session, session_id: UUID) -> ChatSession:
    """Fetch a chat session belonging to the current user or raise 404."""
    session = (
        db.query(ChatSession)
        .filter(
            ChatSession.id == session_id,
            ChatSession.user_id == DEFAULT_USER_ID,
        )
        .first()
    )
    if not session:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Chat session not found.",
        )
    return session

def _prune_oldest_sessions(db: Session, user_id: str, max_keep: int) -> None:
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
def list_chat_sessions(db: Session = Depends(get_db)) -> List[ChatSessionResponse]:
    """Return all chat sessions ordered by most recently updated."""
    sessions = (
        db.query(ChatSession)
        .filter(ChatSession.user_id == DEFAULT_USER_ID)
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
    db: Session = Depends(get_db),
) -> ChatSessionResponse:
    """Create a new chat thread and prune oldest threads if over the user limit."""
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
        user_id=DEFAULT_USER_ID,
        title=payload.title.strip() or "New Recipe Chat",
        target_recipe_id=valid_recipe_id,
    )
    db.add(new_session)
    db.flush()

    # Keep at most MAX_SESSIONS_PER_USER sessions (including the newly added one)
    _prune_oldest_sessions(db, DEFAULT_USER_ID, MAX_SESSIONS_PER_USER)
    
    db.commit()
    db.refresh(new_session)
    return _to_session_response(new_session)


@router.get("/sessions/{session_id}", response_model=ChatSessionDetailResponse)
def get_chat_session_detail(
    session_id: UUID,
    db: Session = Depends(get_db),
) -> ChatSessionDetailResponse:
    """Return a chat session along with its chronological message history."""
    session = _get_user_session_or_404(db, session_id)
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
    response_model=ChatMessageResponse,
    status_code=status.HTTP_201_CREATED,
)
def add_chat_message(
    session_id: UUID,
    payload: ChatMessageCreateRequest,
    request: Request,
    db: Session = Depends(get_db),
) -> ChatMessageResponse:
    """Append a user or AI message and generate a food-aware AI reply for user turns."""
    session = _get_user_session_or_404(db, session_id)

    normalized_sender = payload.sender.strip().lower()
    if normalized_sender not in {"user", "ai"}:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Sender must be 'user' or 'ai'.",
        )

    cnn_metadata = payload.cnnMetadata
    classifier = getattr(request.app.state, "food_classifier", None)

    if normalized_sender == "user" and payload.imageUrl and classifier is not None:
        cnn_metadata = classifier.predict_from_source(payload.imageUrl)

    new_message = ChatMessage(
        session_id=session.id,
        sender=normalized_sender,
        message_text=payload.messageText,
        image_url=payload.imageUrl,
        hidden_context=payload.hiddenContext,
        cnn_metadata=payload.cnnMetadata,
    )
    session.updated_at = utc_now()

    db.add(new_message)

    if normalized_sender == "user":
        active_restrictions = _get_active_restriction_keys(db, DEFAULT_USER_ID)
        ai_reply_text = _build_food_aware_response(
            user_text=payload.messageText,
            cnn_result=cnn_metadata,
            active_restrictions=active_restrictions,
        )
        ai_message = ChatMessage(
            session_id=session.id,
            sender="ai",
            message_text=ai_reply_text,
            cnn_metadata=cnn_metadata,
        )
        db.add(ai_message)

    db.commit()
    db.refresh(new_message)
    return _to_message_response(new_message)


@router.delete(
    "/sessions/{session_id}",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_chat_session(
    session_id: UUID,
    db: Session = Depends(get_db),
) -> None:
    """Delete a chat session and cascade-delete all its messages."""
    session = _get_user_session_or_404(db, session_id)
    db.delete(session)
    db.commit()