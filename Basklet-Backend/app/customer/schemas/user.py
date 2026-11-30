
from datetime import datetime

from pydantic import BaseModel, EmailStr, Field, ConfigDict


class UserProfileUpdate(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)


class UserCreate(BaseModel):
    full_name: str = Field(min_length=6, max_length=100)
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)


class UserLogin(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    full_name: str
    email: EmailStr
    role: str
    profile_image: str | None = None


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


class GoogleLoginRequest(BaseModel):
    id_token: str = Field(min_length=1)


class UserProfileResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    full_name: str
    created_at: datetime
    profile_image: str | None = None


class UserAccountResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    email: EmailStr
    is_active: bool
    is_verified: bool
    created_at: datetime


class CompleteProfileResponse(BaseModel):
    account: UserAccountResponse
    profile: UserProfileResponse
