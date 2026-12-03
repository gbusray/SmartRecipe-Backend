from datetime import datetime
from typing import Any, Dict, List, Optional
from uuid import UUID

from pydantic import BaseModel, ConfigDict, EmailStr, Field


class UserProfileResponse(BaseModel):
    """Response schema matching Angular's UserProfile interface."""

    model_config = ConfigDict(from_attributes=True)

    name: str
    email: EmailStr
    activeAllergens: List[str]


class UpdateRestrictionsRequest(BaseModel):
    """Request schema for updating a user's active dietary restrictions."""

    activeAllergens: List[str]

class RecipeResponse(BaseModel):
    """Response schema for built-in catalog recipes (granny and classic)."""

    id: str
    titleKey: str
    recipeType: str
    imageUrl: str
    tagKeys: List[str]
    conflictingAllergens: List[str]
    baseRecipeJson: Dict[str, Any]


class SaveRecipeRequest(BaseModel):
    """Request payload sent from Angular when saving an adapted recipe."""

    sourceRecipeId: Optional[str] = None
    title: str
    imageUrl: str
    tagKeys: List[str] = []
    adaptedRecipeJson: Dict[str, Any]
    appliedRestrictions: List[str] = []


class SavedRecipeResponse(BaseModel):
    """Response schema for recipes stored in the user's personal vault."""

    id: UUID
    sourceRecipeId: Optional[str] = None
    title: str
    imageUrl: str
    tagKeys: List[str]
    adaptedRecipeJson: Dict[str, Any]
    appliedRestrictions: List[str]
    createdAt: datetime

class ChatMessageCreateRequest(BaseModel):
    """Request schema for appending a new message to a chat session."""

    sender: str  # 'user' or 'ai'
    messageText: str
    imageUrl: Optional[str] = None
    hiddenContext: Optional[Dict[str, Any]] = None
    cnnMetadata: Optional[Dict[str, Any]] = None


class ChatMessageResponse(BaseModel):
    """Response schema representing a single persisted chat turn."""

    id: UUID
    sessionId: UUID
    sender: str
    messageText: str
    imageUrl: Optional[str] = None
    hiddenContext: Optional[Dict[str, Any]] = None
    cnnMetadata: Optional[Dict[str, Any]] = None
    createdAt: datetime


class ChatSessionCreateRequest(BaseModel):
    """Request schema for starting a new chat session."""

    title: str = "New Recipe Chat"
    targetRecipeId: Optional[str] = None


class ChatSessionResponse(BaseModel):
    """Summary schema for listing user chat sessions in the sidebar."""

    id: UUID
    title: str
    targetRecipeId: Optional[str] = None
    createdAt: datetime
    updatedAt: datetime


class ChatSessionDetailResponse(ChatSessionResponse):
    """Detailed chat session payload including ordered messages."""

    messages: List[ChatMessageResponse] = []

class DietaryRestrictionItem(BaseModel):
    """Lookup item returned from dietary_restrictions table."""

    model_config = ConfigDict(from_attributes=True)

    code: str
    i18nKey: str = Field(validation_alias="i18n_key")
    description: Optional[str] = None


class CustomRestrictionRequest(BaseModel):
    """Payload for adding a user-defined custom restriction tag."""

    label: str