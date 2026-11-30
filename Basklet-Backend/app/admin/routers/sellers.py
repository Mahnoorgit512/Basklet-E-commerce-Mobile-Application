
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User

from app.admin.schemas.sellers import (
    SellerDecisionRequest,
    AdminSellerApplicationResponse,
    AdminSellerListResponse,
)

from app.admin.services.seller_service import (
    get_seller_applications,
    get_seller_application_details,
    decide_seller_application,
)


router = APIRouter(
    prefix="/admin/sellers",
    tags=["Admin Seller Management"]
)


@router.get(
    "/",
    response_model=AdminSellerListResponse
)
def list_seller_applications(
    search: str = "",
    application_status: str = Query(default="all"),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=10, ge=1, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return get_seller_applications(
        db=db,
        search=search,
        application_status=application_status,
        page=page,
        page_size=page_size
    )


@router.get(
    "/{application_id}",
    response_model=AdminSellerApplicationResponse
)
def seller_application_details(
    application_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return get_seller_application_details(
        db,
        application_id
    )


@router.patch(
    "/{application_id}/decision",
    response_model=AdminSellerApplicationResponse
)
def review_seller_application(
    application_id: int,
    data: SellerDecisionRequest,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return decide_seller_application(
        db=db,
        application_id=application_id,
        admin_id=admin.id,
        data=data
    )
