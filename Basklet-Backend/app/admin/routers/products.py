from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User

from app.admin.schemas.products import (
    AdminProductListResponse,
    AdminProductDetailResponse,
    AdminProductStatusUpdate,
)

from app.admin.services.product_service import (
    get_admin_products,
    get_admin_product_details,
    update_admin_product_status,
)

router = APIRouter(
    prefix="/admin/products",
    tags=["Admin Products"],
)


@router.get("/", response_model=AdminProductListResponse)
def list_products(
    search: str = "",
    is_active: bool | None = None,
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    return get_admin_products(
        db=db,
        search=search,
        is_active=is_active,
        page=page,
        page_size=page_size,
    )


@router.get("/{product_id}", response_model=AdminProductDetailResponse)
def product_details(
    product_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    product = get_admin_product_details(db, product_id)

    if not product:
        raise HTTPException(
            status_code=404,
            detail="Product not found",
        )

    return product


@router.patch("/{product_id}/status")
def change_product_status(
    product_id: int,
    data: AdminProductStatusUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    product = update_admin_product_status(
        db=db,
        product_id=product_id,
        is_active=data.is_active,
    )

    if not product:
        raise HTTPException(
            status_code=404,
            detail="Product not found",
        )

    return product