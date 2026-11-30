from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.order import (
    CheckoutCreate,
    OrderResponse,
    OrderCancelRequest
)
from app.customer.services.order_service import (
    create_order,
    get_user_orders,
    get_user_order,
    cancel_order
)

router = APIRouter(tags=["Orders"])


@router.post(
    "/checkout",
    response_model=OrderResponse,
    status_code=status.HTTP_201_CREATED
)
def checkout(
    data: CheckoutCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return create_order(db, current_user.id, data)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error))


@router.get("/orders", response_model=list[OrderResponse])
def list_orders(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_user_orders(db, current_user.id)


@router.get("/orders/{order_id}", response_model=OrderResponse)
def order_details(
    order_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return get_user_order(db, current_user.id, order_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.patch("/orders/{order_id}/cancel", response_model=OrderResponse)
def cancel_customer_order(
    order_id: int,
    data: OrderCancelRequest,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return cancel_order(
            db,
            current_user.id,
            order_id,
            data.reason
        )
    except ValueError as error:
        message = str(error)
        code = 404 if message == "Order not found." else 400
        raise HTTPException(status_code=code, detail=message)