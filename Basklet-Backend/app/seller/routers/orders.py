from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app.core.dependencies import (
    get_db,
    get_current_seller,
)

from app.customer.models.users import User

from app.seller.services.order_service import (
    get_seller_orders,
    get_seller_order_details,
)

from app.seller.schemas.orders import (
    SellerOrderListResponse,
    SellerOrderResponse,
)

from app.seller.schemas.fulfillment import (
    SellerFulfillmentUpdate,
    SellerCODPaymentUpdate,
)

from app.seller.services.fulfillment_service import (
    get_seller_fulfillment,
    update_seller_fulfillment,
    update_seller_cod_payment,
)


router = APIRouter(
    prefix="/seller/orders",
    tags=["Seller Orders"],
)


# --------------------------------------------------
# GET ALL SELLER ORDERS
# --------------------------------------------------

@router.get(
    "/",
    response_model=SellerOrderListResponse,
)
def list_seller_orders(
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    status: str | None = Query(None),
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return get_seller_orders(
        db=db,
        seller_id=current_seller.id,
        page=page,
        page_size=page_size,
        status=status,
    )


# --------------------------------------------------
# GET SELLER ORDER DETAILS
# --------------------------------------------------

@router.get(
    "/{order_id}",
    response_model=SellerOrderResponse,
)
def seller_order_details(
    order_id: int,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    result = get_seller_order_details(
        db=db,
        seller_id=current_seller.id,
        order_id=order_id,
    )

    if not result:
        raise HTTPException(
            status_code=404,
            detail=(
                "Order not found or it does not "
                "contain your products"
            ),
        )

    return result


# --------------------------------------------------
# GET SELLER FULFILLMENT DETAILS
# --------------------------------------------------

@router.get("/{order_id}/fulfillment")
def seller_fulfillment_details(
    order_id: int,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    try:
        return get_seller_fulfillment(
            db=db,
            seller_id=current_seller.id,
            order_id=order_id,
        )

    except ValueError as error:
        raise HTTPException(
            status_code=404,
            detail=str(error),
        )


# --------------------------------------------------
# UPDATE SELLER FULFILLMENT STATUS
# --------------------------------------------------

@router.patch("/{order_id}/fulfillment")
def update_fulfillment_status(
    order_id: int,
    data: SellerFulfillmentUpdate,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    try:
        return update_seller_fulfillment(
            db=db,
            seller_id=current_seller.id,
            order_id=order_id,
            data=data,
        )

    except ValueError as error:
        message = str(error)

        status_code = (
            404
            if (
                "not found" in message.lower()
                or "does not contain" in message.lower()
            )
            else 400
        )

        raise HTTPException(
            status_code=status_code,
            detail=message,
        )


# --------------------------------------------------
# CONFIRM COD CASH COLLECTION AFTER DELIVERY
# --------------------------------------------------

@router.patch("/{order_id}/cod-payment")
def update_cod_payment_status(
    order_id: int,
    data: SellerCODPaymentUpdate,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    try:
        return update_seller_cod_payment(
            db=db,
            seller_id=current_seller.id,
            order_id=order_id,
            payment_status=data.status,
        )

    except ValueError as error:
        message = str(error)

        status_code = (
            404
            if "not found" in message.lower()
            else 400
        )

        raise HTTPException(
            status_code=status_code,
            detail=message,
        )