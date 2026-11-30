from datetime import datetime, timezone
from fastapi import HTTPException, status
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.seller.models.seller_application import SellerApplication
from app.seller.schemas.seller_application import SellerApplicationCreate


def get_user_application(db: Session, user_id: int):
    return db.scalar(
        select(SellerApplication).where(
            SellerApplication.user_id == user_id
        )
    )


def submit_application(
    db: Session,
    user_id: int,
    data: SellerApplicationCreate
):
    existing = get_user_application(db, user_id)

    if existing:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="You have already submitted a seller application."
        )

    application = SellerApplication(
        user_id=user_id,
        **data.model_dump(),
        status="pending"
    )

    db.add(application)
    db.commit()
    db.refresh(application)

    return application


def resubmit_application(
    db: Session,
    user_id: int,
    data: SellerApplicationCreate
):
    application = get_user_application(db, user_id)

    if not application:
        raise HTTPException(
            status_code=404,
            detail="Seller application not found."
        )

    if application.status != "rejected":
        raise HTTPException(
            status_code=400,
            detail="Only rejected applications can be resubmitted."
        )

    for field, value in data.model_dump().items():
        setattr(application, field, value)

    application.status = "pending"
    application.rejection_reason = None
    application.reviewed_by = None
    application.reviewed_at = None

    db.commit()
    db.refresh(application)

    return application



def update_seller_profile(db, user_id: int, update_data):
    application = get_user_application(db, user_id)

    if not application:
        return None

    if application.status != "approved":
        raise ValueError("Only approved sellers can update their business profile")

    data = update_data.model_dump(exclude_unset=True)

    for field, value in data.items():
        if isinstance(value, str):
            value = value.strip()

        setattr(application, field, value)

    db.commit()
    db.refresh(application)

    return application
