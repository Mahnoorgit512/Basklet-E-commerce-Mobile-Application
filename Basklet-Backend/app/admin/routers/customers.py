from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User
from app.admin.schemas.customers import (
    CustomerListResponse,
    CustomerDetailResponse,
    CustomerStatusUpdate,
)
from app.admin.services.customer_services import (
    get_customers,
    get_customer_details,
    update_customer_status,
)

router = APIRouter(
    prefix="/admin/customers",
    tags=["Admin Customer Management"],
)


@router.get("/", response_model=CustomerListResponse)
def list_customers(
    search: str | None = Query(default=None, max_length=255),
    is_active: bool | None = Query(default=None),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=10, ge=1, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    return get_customers(
        db=db,
        search=search,
        is_active=is_active,
        page=page,
        page_size=page_size,
    )


@router.get("/{customer_id}", response_model=CustomerDetailResponse)
def customer_details(
    customer_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    customer = get_customer_details(db, customer_id)

    if not customer:
        raise HTTPException(
            status_code=404,
            detail="Customer not found.",
        )

    return customer


@router.patch(
    "/{customer_id}/status",
    response_model=CustomerDetailResponse,
)
def change_customer_status(
    customer_id: int,
    data: CustomerStatusUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    customer = update_customer_status(
        db,
        customer_id,
        data.is_active,
    )

    if not customer:
        raise HTTPException(
            status_code=404,
            detail="Customer not found.",
        )

    return customer