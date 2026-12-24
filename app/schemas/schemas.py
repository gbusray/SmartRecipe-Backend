from datetime import datetime
from typing import Any, Dict, List, Literal, Optional
from uuid import UUID

from pydantic import BaseModel, ConfigDict, EmailStr, Field


class UserProfileResponse(BaseModel):
    """Response schema matching Angular's UserProfile interface."""

    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str
    email: EmailStr
    avatarUrl: Optional[str] = None
    hasPassword: bool = True
    activeAllergens: List[str]


class RegisterRequest(BaseModel):
    """Request schema for creating a new user account with optional dietary restrictions."""

    name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length=6, max_length=128)
    activeAllergens: List[str] = Field(default_factory=list)
    customRestrictions: List[str] = Field(default_factory=list)


class LoginRequest(BaseModel):
    """Request schema for email/password authentication."""

    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class GoogleAuthRequest(BaseModel):
    """Request schema for Google Identity Services ID token authentication."""

    idToken: str = Field(min_length=20)


class AuthResponse(BaseModel):
    """JWT access token plus authenticated user profile payload."""

    accessToken: str
    tokenType: str = "bearer"
    user: UserProfileResponse


class UpdateProfileRequest(BaseModel):
    """Request schema for updating a user's display name and email."""

    name: str = Field(min_length=2, max_length=100)
    email: EmailStr


class ChangePasswordRequest(BaseModel):
    """Request schema for authenticated password change or initial creation inside Profile settings."""

    currentPassword: Optional[str] = Field(default=None, max_length=128)
    newPassword: str = Field(min_length=6, max_length=128)


class ForgotPasswordRequest(BaseModel):
    """Request schema initiating a password reset flow for an email address."""

    email: EmailStr


class ForgotPasswordResponse(BaseModel):
    """Response schema for forgot-password requests."""

    message: str
    expiresInMinutes: int = 15
    devResetCode: Optional[str] = None


class ResetPasswordRequest(BaseModel):
    """Request schema verifying a reset code and setting a new password."""

    email: EmailStr
    resetCode: str = Field(min_length=6, max_length=12)
    newPassword: str = Field(min_length=6, max_length=128)


class MessageResponse(BaseModel):
    """Generic confirmation payload."""

    message: str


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


class UpdateSavedRecipeRequest(BaseModel):
    """Request payload for updating a saved recipe's cover image or title."""

    imageUrl: Optional[str] = None
    title: Optional[str] = None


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

class ActiveRestrictionContext(BaseModel):
    """Normalized dietary restriction entry (standard or custom_...) passed to LLM."""

    code: str
    label: str
    isCustom: bool = False
    description: Optional[str] = None


class ChatPreferences(BaseModel):
    """Optional adaptation preferences such as kitchen appliance or serving count."""

    appliance: Literal["standard", "thermomix", "airfryer"] = "standard"
    servings: Optional[int] = Field(default=None, ge=1, le=20)
    cnnModel: Optional[str] = None


class AllergenAlert(BaseModel):
    """Explicit allergen conflict warning surfaced in the structured UI card."""

    allergenCode: Optional[str] = None
    allergenLabel: str
    severity: Literal["critical", "warning", "info"] = "warning"
    conflictingIngredient: str
    reason: str


class IngredientSubstitution(BaseModel):
    """Original-to-safe ingredient replacement pair with ratio and culinary rationale."""

    originalIngredient: str
    replacementIngredient: str
    ratioOrAmount: str
    reason: str
    affectedRestrictionCode: Optional[str] = None


class AdaptedIngredient(BaseModel):
    """Single ingredient line in the adapted safe recipe."""

    item: str
    amount: str
    isSubstituted: bool = False
    note: Optional[str] = None


class ApplianceTip(BaseModel):
    """Optional step-by-step cooking instructions tailored to a kitchen appliance."""

    appliance: str
    instruction: str = ""
    steps: List[str] = Field(default_factory=list)


class AdaptedRecipeDetail(BaseModel):
    """Structured safe recipe compatible with user_saved_recipes storage."""

    title: str
    servings: int = Field(default=2, ge=1)
    prepTimeMin: int = Field(default=20, ge=1)
    ingredients: List[AdaptedIngredient] = Field(default_factory=list)
    steps: List[str] = Field(default_factory=list)
    standardSteps: List[str] = Field(default_factory=list)
    applianceTips: List[ApplianceTip] = Field(default_factory=list)
    safetyNotes: List[str] = Field(default_factory=list)


class RecipeAdaptationPayload(BaseModel):
    """Structured Gemini LLM response schema persisted on AI chat messages."""

    responseType: Literal["recipe_adaptation", "general_chat", "clarification_needed"]
    language: Literal["tr", "en"]
    safetyStatus: Literal["safe", "adapted_with_warnings", "unsafe_cannot_adapt"] = "safe"
    summaryText: str
    appliedRestrictions: List[ActiveRestrictionContext] = Field(default_factory=list)
    allergenAlerts: List[AllergenAlert] = Field(default_factory=list)
    substitutions: List[IngredientSubstitution] = Field(default_factory=list)
    adaptedRecipe: Optional[AdaptedRecipeDetail] = None
    followUpSuggestions: List[str] = Field(default_factory=list)


class ChatMessageCreateRequest(BaseModel):
    """Request schema for appending a new message to a chat session."""

    sender: str  # 'user' or 'ai'
    messageText: str
    language: Literal["tr", "en"] = "tr"
    imageUrl: Optional[str] = None
    hiddenContext: Optional[Dict[str, Any]] = None
    cnnMetadata: Optional[Dict[str, Any]] = None
    activeRestrictions: Optional[List[ActiveRestrictionContext]] = None
    preferences: Optional[ChatPreferences] = None


class ChatMessageResponse(BaseModel):
    """Response schema representing a single persisted chat turn."""

    id: UUID
    sessionId: UUID
    sender: str
    messageText: str
    imageUrl: Optional[str] = None
    hiddenContext: Optional[Dict[str, Any]] = None
    cnnMetadata: Optional[Dict[str, Any]] = None
    adaptationData: Optional[RecipeAdaptationPayload] = None
    createdAt: datetime


class ChatTurnResponse(BaseModel):
    """Combined response containing the persisted user message and generated AI reply."""

    userMessage: ChatMessageResponse
    aiMessage: Optional[ChatMessageResponse] = None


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