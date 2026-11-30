
from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User
from app.admin.schemas.orders import (
    AdminOrderListResponse,
    AdminOrderDetailResponse,
    AdminOrderStatusUpdate,
)
from app.admin.services.order_services import (
    get_admin_orders,
    get_admin_order_details,
    update_admin_order_status,
)

router = APIRouter(
    prefix="/admin/orders",
    tags=["Admin Order Management"],
)


@router.get("/", response_model=AdminOrderListResponse)
def list_orders(
    search: str | None = None,
    status: str | None = None,
    payment_status: str | None = None,
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    return get_admin_orders(
        db=db,
        search=search,
        status=status,
        payment_status=payment_status,
        page=page,
        page_size=page_size,
    )


@router.get("/{order_id}", response_model=AdminOrderDetailResponse)
def order_details(
    order_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    return get_admin_order_details(db, order_id)


@router.patch("/{order_id}/status", response_model=AdminOrderDetailResponse)
def update_order_status(
    order_id: int,
    data: AdminOrderStatusUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    return update_admin_order_status(db, order_id, data.status)
