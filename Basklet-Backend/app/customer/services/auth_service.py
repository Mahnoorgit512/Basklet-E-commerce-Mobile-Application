
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.customer.models.users import User
from app.customer.models.user_profile import UserProfile
from app.customer.schemas.user import UserCreate
from app.core.security import hash_password,verify_password

def register_user(db: Session, user_data: UserCreate):
    email = str(user_data.email).strip().lower()

    existing_user = db.scalar(
        select(User).where(User.email == email)
    )

    if existing_user:
        raise ValueError("Email is already registered.")

    try:
        db_user = User(
            email=email,
            password_hash=hash_password(user_data.password)
        )

        db.add(db_user)
        db.flush()
        db_profile = UserProfile(
            user_id=db_user.id,
            full_name=user_data.full_name.strip()
        )

        db.add(db_profile)

        db.commit()

        db.refresh(db_user)
        db.refresh(db_profile)
        return db_user, db_profile

    except Exception:
        db.rollback()
        raise
    
    

def login_user(db: Session, email: str, password: str):
    email = email.strip().lower()
    user = db.scalar(
        select(User).where(User.email == email)
    )

    if not user:
        raise ValueError("Invalid email or password.")

    if not verify_password(password, user.password_hash):
        raise ValueError("Invalid email or password.")

    if not user.is_active:
        raise ValueError("This account is inactive.")

    return user
    
