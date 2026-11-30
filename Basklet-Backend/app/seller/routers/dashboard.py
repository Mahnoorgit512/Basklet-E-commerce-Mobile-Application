
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_seller
from app.customer.models.users import User
from app.seller.services.dashboard_service import (
    get_seller_dashboard_analytics,
)

router = APIRouter(
    prefix="/seller/dashboard",
    tags=["Seller Dashboard"],
)


@router.get("/analytics")
def seller_dashboard_analytics(
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return get_seller_dashboard_analytics(
        db=db,
        seller_id=current_seller.id,
    )
