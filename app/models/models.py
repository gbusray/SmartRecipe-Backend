from datetime import datetime, timezone
import uuid

from sqlalchemy import Boolean, Column, DateTime, ForeignKey, String, Text
from sqlalchemy.dialects.postgresql import ARRAY, JSONB, UUID
from sqlalchemy.orm import relationship

from app.core.database import Base


def utc_now() -> datetime:
    """Return the current timezone-aware UTC timestamp."""
    return datetime.now(timezone.utc)


class User(Base):
    """ORM model for the users table."""

    __tablename__ = "users"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name = Column(String(100), nullable=False)
    email = Column(String(255), unique=True, nullable=False, index=True)
    password_hash = Column(String(255), nullable=False)
    has_password = Column(Boolean, nullable=False, default=True)
    avatar_url = Column(Text, nullable=True)
    preferred_lang = Column(String(5), default="tr")
    created_at = Column(DateTime(timezone=True), default=utc_now)
    updated_at = Column(DateTime(timezone=True), default=utc_now, onupdate=utc_now)

    restrictions = relationship(
        "UserRestriction",
        back_populates="user",
        cascade="all, delete-orphan",
    )
    saved_recipes = relationship(
        "UserSavedRecipe",
        back_populates="user",
        cascade="all, delete-orphan",
    )
    chat_sessions = relationship(
        "ChatSession",
        back_populates="user",
        cascade="all, delete-orphan",
    )


class DietaryRestriction(Base):
    """ORM lookup model for supported dietary restrictions (standard + per-user custom)."""

    __tablename__ = "dietary_restrictions"

    code = Column(String(50), primary_key=True)
    i18n_key = Column(String(100), unique=True, nullable=False)
    description = Column(Text, nullable=True)
    created_by_user_id = Column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=True,
    )


class UserRestriction(Base):
    """ORM junction model mapping users to active dietary restrictions."""

    __tablename__ = "user_restrictions"

    user_id = Column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        primary_key=True,
    )
    restriction_code = Column(
        String(50),
        ForeignKey("dietary_restrictions.code", ondelete="CASCADE"),
        primary_key=True,
    )
    created_at = Column(DateTime(timezone=True), default=utc_now)

    user = relationship("User", back_populates="restrictions")


class Recipe(Base):
    """ORM model for built-in granny and classic catalog recipes."""

    __tablename__ = "recipes"

    id = Column(String(64), primary_key=True)
    title_key = Column(String(100), nullable=False)
    recipe_type = Column(String(20), nullable=False)
    image_url = Column(Text, nullable=False)
    tag_keys = Column(ARRAY(Text), nullable=False, default=list)
    conflicting_allergens = Column(ARRAY(Text), nullable=True, default=list)
    base_recipe_json = Column(JSONB, nullable=False)
    created_at = Column(DateTime(timezone=True), default=utc_now)


class UserSavedRecipe(Base):
    """ORM model for recipes saved or adapted by a user."""

    __tablename__ = "user_saved_recipes"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
    )
    source_recipe_id = Column(
        String(64),
        ForeignKey("recipes.id", ondelete="SET NULL"),
        nullable=True,
    )
    title = Column(String(255), nullable=False)
    image_url = Column(Text, nullable=False)
    tag_keys = Column(ARRAY(Text), nullable=False, default=list)
    adapted_recipe_json = Column(JSONB, nullable=False)
    applied_restrictions = Column(ARRAY(Text), nullable=True, default=list)
    created_at = Column(DateTime(timezone=True), default=utc_now)

    user = relationship("User", back_populates="saved_recipes")


class ChatSession(Base):
    """ORM model grouping chat messages into conversation sessions."""

    __tablename__ = "chat_sessions"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
    )
    title = Column(String(255), nullable=False, default="New Recipe Chat")
    target_recipe_id = Column(
        String(64),
        ForeignKey("recipes.id", ondelete="SET NULL"),
        nullable=True,
    )
    created_at = Column(DateTime(timezone=True), default=utc_now)
    updated_at = Column(DateTime(timezone=True), default=utc_now, onupdate=utc_now)

    user = relationship("User", back_populates="chat_sessions")
    messages = relationship(
        "ChatMessage",
        back_populates="session",
        cascade="all, delete-orphan",
    )


class ChatMessage(Base):
    """ORM model storing chat turns, images, hidden context, and CNN metadata."""

    __tablename__ = "chat_messages"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    session_id = Column(
        UUID(as_uuid=True),
        ForeignKey("chat_sessions.id", ondelete="CASCADE"),
        nullable=False,
    )
    sender = Column(String(10), nullable=False)
    message_text = Column(Text, nullable=False)
    image_url = Column(Text, nullable=True)
    hidden_context = Column(JSONB, nullable=True)
    cnn_metadata = Column(JSONB, nullable=True)
    adaptation_data = Column(JSONB, nullable=True)
    created_at = Column(DateTime(timezone=True), default=utc_now)

    session = relationship("ChatSession", back_populates="messages")


class PasswordResetToken(Base):
    """ORM model storing time-limited, single-use password reset verification codes."""

    __tablename__ = "password_reset_tokens"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
    )
    code_hash = Column(String(255), nullable=False)
    expires_at = Column(DateTime(timezone=True), nullable=False)
    used_at = Column(DateTime(timezone=True), nullable=True)
    created_at = Column(DateTime(timezone=True), default=utc_now)