from sqlalchemy import select
from sqlalchemy.orm import Session
from app.customer.models.users import User
from app.customer.models.user_profile import UserProfile


def get_user_profile(db: Session, user_id: int):
    user = db.scalar(
        select(User).where(User.id == user_id)
    )

    if user is None:
        raise ValueError("User not found.")

    profile = db.scalar(
        select(UserProfile).where(
            UserProfile.user_id == user_id
        )
    )

    if profile is None:
        raise ValueError("User profile not found.")

    return {
        "account": user,
        "profile": profile
    }


def update_user_profile(
    db: Session,
    user_id: int,
    full_name: str
):
    profile = db.scalar(
        select(UserProfile).where(
            UserProfile.user_id == user_id
        )
    )

    if profile is None:
        raise ValueError("User profile not found.")

    profile.full_name = full_name.strip()

    db.commit()
    db.refresh(profile)

    return get_user_profile(db, user_id)