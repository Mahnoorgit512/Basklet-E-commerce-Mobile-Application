from decimal import Decimal
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.cart import (
    CartItemCreate,
    CartItemUpdate,
    CartItemResponse,
    CartResponse
)
from app.customer.services.cart_service import (
    get_cart,
    add_to_cart,
    update_cart_quantity,
    remove_from_cart
)

router = APIRouter(prefix="/cart", tags=["Cart"])


def build_cart_response(db: Session, user_id: int):
    rows = get_cart(db, user_id)
    items = []
    total = Decimal("0.00")
    total_quantity = 0

    for cart_item, product in rows:
        subtotal = product.price * cart_item.quantity

        items.append(
            CartItemResponse(
                product_id=product.id,
                name=product.name,
                price=product.price,
                image_url=product.image_url,
                quantity=cart_item.quantity,
                subtotal=subtotal
            )
        )

        total += subtotal
        total_quantity += cart_item.quantity

    return CartResponse(
        items=items,
        total=total,
        total_quantity=total_quantity
    )


@router.get("/", response_model=CartResponse)
def view_cart(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return build_cart_response(db, current_user.id)


@router.post("/items", response_model=CartResponse)
def add_cart_item(
    data: CartItemCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        add_to_cart(
            db,
            current_user.id,
            data.product_id,
            data.quantity
        )
        return build_cart_response(db, current_user.id)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error))


@router.patch("/items/{product_id}", response_model=CartResponse)
def update_cart_item(
    product_id: int,
    data: CartItemUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        update_cart_quantity(
            db,
            current_user.id,
            product_id,
            data.quantity
        )
        return build_cart_response(db, current_user.id)
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error))


@router.delete("/items/{product_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_cart_item(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        remove_from_cart(db, current_user.id, product_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))