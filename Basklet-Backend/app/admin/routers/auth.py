
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User

from app.admin.schemas.auth import (
    AdminLoginRequest,
    AdminLoginResponse,
    AdminProfileResponse,
    ForgotPasswordRequest,
    ForgotPasswordResponse,
    ResetPasswordRequest,
    ResetPasswordResponse
)

from app.admin.services.auth_service import (
    admin_login,
    get_admin_profile
)

from app.admin.services.password_reset_service import (
    request_admin_password_reset,
    reset_admin_password
)


router = APIRouter(
    prefix="/admin/auth",
    tags=["Admin Authentication"]
)


@router.post("/login", response_model=AdminLoginResponse)
def login(
    data: AdminLoginRequest,
    db: Session = Depends(get_db)
):
    return admin_login(db, data.email, data.password)


@router.get("/me", response_model=AdminProfileResponse)
def me(
    admin: User = Depends(get_current_admin)
):
    return get_admin_profile(admin)


@router.post(
    "/forgot-password",
    response_model=ForgotPasswordResponse
)
def forgot_password(
    data: ForgotPasswordRequest,
    db: Session = Depends(get_db)
):
    return request_admin_password_reset(db, data.email)


@router.post(
    "/reset-password",
    response_model=ResetPasswordResponse
)
def reset_password(
    data: ResetPasswordRequest,
    db: Session = Depends(get_db)
):
    return reset_admin_password(
        db,
        data.token,
        data.new_password,
        data.confirm_password
    )
