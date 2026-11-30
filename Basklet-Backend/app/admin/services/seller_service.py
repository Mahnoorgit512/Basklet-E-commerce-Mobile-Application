from datetime import datetime, timezone
import math
from fastapi import HTTPException
from sqlalchemy import select, or_, func
from sqlalchemy.orm import Session
from app.customer.models.users import User
from app.seller.models.seller_application import SellerApplication
from app.admin.schemas.sellers import SellerDecisionRequest


VALID_STATUSES = {
    "pending",
    "approved",
    "rejected",
    "suspended"
}


def get_seller_applications(
    db: Session,
    search: str = "",
    application_status: str = "all",
    page: int = 1,
    page_size: int = 10
):
    query = select(SellerApplication)

    if application_status != "all":
        if application_status not in VALID_STATUSES:
            raise HTTPException(
                status_code=400,
                detail="Invalid seller application status."
            )

        query = query.where(
            SellerApplication.status == application_status
        )

    if search.strip():
        term = f"%{search.strip()}%"
        query = query.where(
            or_(
                SellerApplication.business_name.ilike(term),
                SellerApplication.owner_name.ilike(term),
                SellerApplication.business_email.ilike(term),
                SellerApplication.phone.ilike(term),
                SellerApplication.city.ilike(term)
            )
        )

    total = db.scalar(
        select(func.count()).select_from(query.subquery())
    ) or 0

    total_pages = math.ceil(total / page_size) if total else 0

    items = db.scalars(
        query
        .order_by(SellerApplication.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    ).all()

    return {
        "items": items,
        "total": total,
        "page": page,
        "page_size": page_size,
        "total_pages": total_pages
    }


def get_seller_application_details(
    db: Session,
    application_id: int
):
    application = db.get(
        SellerApplication,
        application_id
    )

    if not application:
        raise HTTPException(
            status_code=404,
            detail="Seller application not found."
        )

    return application


def decide_seller_application(
    db: Session,
    application_id: int,
    admin_id: int,
    data: SellerDecisionRequest
):
    application = get_seller_application_details(
        db,
        application_id
    )

    user = db.get(User, application.user_id)

    if not user:
        raise HTTPException(
            status_code=404,
            detail="Applicant account not found."
        )

    new_status = data.status

    if new_status == "approved":
        if application.status not in {"pending", "suspended"}:
            raise HTTPException(
                status_code=400,
                detail="This application cannot be approved from its current status."
            )

        application.status = "approved"
        application.rejection_reason = None
        user.role = "seller"

    elif new_status == "rejected":
        if application.status != "pending":
            raise HTTPException(
                status_code=400,
                detail="Only pending applications can be rejected."
            )

        if not data.rejection_reason or not data.rejection_reason.strip():
            raise HTTPException(
                status_code=400,
                detail="Please provide a reason for rejection."
            )

        application.status = "rejected"
        application.rejection_reason = data.rejection_reason.strip()

        if user.role == "seller":
            user.role = "customer"

    elif new_status == "suspended":
        if application.status != "approved":
            raise HTTPException(
                status_code=400,
                detail="Only approved sellers can be suspended."
            )

        application.status = "suspended"
        application.rejection_reason = (
            data.rejection_reason.strip()
            if data.rejection_reason
            else None
        )

    application.reviewed_by = admin_id
    application.reviewed_at = datetime.now(timezone.utc)

    db.commit()
    db.refresh(application)

    return application
