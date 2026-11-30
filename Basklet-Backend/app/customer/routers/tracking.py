from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.tracking import OrderTrackingResponse
from app.customer.services.tracking_service import get_order_tracking

router = APIRouter(prefix="/tracking", tags=["Order Tracking"])


@router.get(
    "/orders/{order_id}",
    response_model=OrderTrackingResponse
)
def track_order(
    order_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return get_order_tracking(
            db,
            current_user.id,
            order_id
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))