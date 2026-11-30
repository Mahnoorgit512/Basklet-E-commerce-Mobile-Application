from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.core.security import create_access_token, hash_password
from app.core.config import settings

from app.customer.models.users import User
from app.customer.models.user_profile import UserProfile

from app.customer.schemas.user import (
    UserCreate,
    UserLogin,
    UserResponse,
    AuthResponse,
    GoogleLoginRequest,
)

from app.customer.schemas.password_reset import (
    ForgotPasswordRequest,
    ForgotPasswordResponse,
    ResetPasswordRequest,
    ResetPasswordResponse,
)

from app.customer.services.auth_service import (
    register_user,
    login_user,
)

from app.customer.services.password_reset_service import (
    request_customer_password_reset,
    reset_customer_password,
)

from google.oauth2 import id_token
from google.auth.transport import requests

import secrets


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"]
)


@router.post(
    "/register",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED
)
def register(
    user_data: UserCreate,
    db: Session = Depends(get_db)
):
    try:
        user, profile = register_user(db, user_data)

        return UserResponse(
            id=user.id,
            full_name=profile.full_name,
            email=user.email,
            role=user.role,
            profile_image=profile.profile_image
        )

    except ValueError as error:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail=str(error)
        )


@router.post(
    "/login",
    response_model=AuthResponse
)
def login(
    user_data: UserLogin,
    db: Session = Depends(get_db)
):
    try:
        user = login_user(
            db,
            user_data.email,
            user_data.password
        )

        profile = db.scalar(
            select(UserProfile).where(
                UserProfile.user_id == user.id
            )
        )

        if not profile:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="User profile not found."
            )

        access_token = create_access_token(user.id)

        return AuthResponse(
            access_token=access_token,
            token_type="bearer",
            user=UserResponse(
                id=user.id,
                full_name=profile.full_name,
                email=user.email,
                role=user.role,
                profile_image=profile.profile_image
            )
        )

    except ValueError as error:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(error)
        )


@router.post(
    "/forgot-password",
    response_model=ForgotPasswordResponse
)
def forgot_password(
    data: ForgotPasswordRequest,
    db: Session = Depends(get_db)
):
    return request_customer_password_reset(
        db,
        data.email
    )


@router.post(
    "/reset-password",
    response_model=ResetPasswordResponse
)
def reset_password(
    data: ResetPasswordRequest,
    db: Session = Depends(get_db)
):
    return reset_customer_password(
        db,
        data.email,
        data.otp,
        data.new_password,
        data.confirm_password
    )


@router.get(
    "/me",
    response_model=UserResponse
)
def get_my_account(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    profile = db.scalar(
        select(UserProfile).where(
            UserProfile.user_id == current_user.id
        )
    )

    if not profile:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="User profile not found."
        )

    return UserResponse(
        id=current_user.id,
        full_name=profile.full_name,
        email=current_user.email,
        role=current_user.role,
        profile_image=profile.profile_image
    )


@router.post(
    "/google",
    response_model=AuthResponse
)
def google_login(
    google_data: GoogleLoginRequest,
    db: Session = Depends(get_db)
):
    try:
        idinfo = id_token.verify_oauth2_token(
            google_data.id_token,
            requests.Request(),
            settings.GOOGLE_CLIENT_ID
        )

        email = idinfo.get("email")
        full_name = idinfo.get("name")
        email_verified = idinfo.get("email_verified", False)

        if not email or not email_verified:
            raise HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Google email is not verified."
            )

        email = email.strip().lower()

        user = db.scalar(
            select(User).where(User.email == email)
        )

        if user:
            if not user.is_active:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="This account is inactive."
                )

            profile = db.scalar(
                select(UserProfile).where(
                    UserProfile.user_id == user.id
                )
            )

        else:
            user = User(
                email=email,
                password_hash=hash_password(
                    secrets.token_urlsafe(32)
                ),
                is_verified=True
            )

            db.add(user)
            db.flush()

            profile = UserProfile(
                user_id=user.id,
                full_name=(
                    full_name or email.split("@")[0]
                )[:100]
            )

            db.add(profile)
            db.commit()
            db.refresh(user)
            db.refresh(profile)

        if not profile:
            raise HTTPException(
                status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
                detail="User profile not found."
            )

        access_token = create_access_token(user.id)

        return AuthResponse(
            access_token=access_token,
            token_type="bearer",
            user=UserResponse(
                id=user.id,
                full_name=profile.full_name,
                email=user.email,
                role=user.role,
                profile_image=profile.profile_image
            )
        )

    except ValueError:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid Google ID token."
        )