import uuid
from pydantic import BaseModel, EmailStr, Field
from typing import Any, Dict


# --- Profile Schemas ---
class ProfileBase(BaseModel):
    preferences: Dict[str, Any] = Field(default_factory=dict)
    learning_goals: Dict[str, Any] = Field(default_factory=dict)
    current_level: str = "beginner"


class ProfileOut(ProfileBase):
    id: uuid.UUID

    class Config:
        from_attributes = True


# --- User Schemas ---
class UserBase(BaseModel):
    email: EmailStr
    full_name: str | None = None
    is_active: bool = True
    is_verified: bool = False


class UserCreate(UserBase):
    password: str = Field(..., min_length=8, description="Password must be at least 8 characters long")


class UserUpdate(BaseModel):
    email: EmailStr | None = None
    password: str | None = Field(None, min_length=8)
    full_name: str | None = None


class UserOut(UserBase):
    id: uuid.UUID
    profile: ProfileOut | None = None

    class Config:
        from_attributes = True


# --- Authentication Schemas ---
class Token(BaseModel):
    access_token: str
    token_type: str
    expires_in: int


class TokenPayload(BaseModel):
    sub: str | None = None
    exp: int | None = None


class LoginRequest(BaseModel):
    email: EmailStr
    password: str
