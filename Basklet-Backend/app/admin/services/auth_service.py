
from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.customer.models.users import User
from app.core.security import verify_password, create_access_token


def admin_login(db: Session, email: str, password: str):
    admin = db.scalar(
        select(User).where(User.email == email)
    )

    if not admin or not verify_password(password, admin.password_hash):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password"
        )

    if admin.role != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin access only"
        )

    if not admin.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="This admin account is inactive"
        )

    return {
        "access_token": create_access_token(admin.id),
        "token_type": "bearer",
        "admin_id": admin.id,
        "email": admin.email,
        "role": admin.role
    }


def get_admin_profile(admin: User):
    return admin
