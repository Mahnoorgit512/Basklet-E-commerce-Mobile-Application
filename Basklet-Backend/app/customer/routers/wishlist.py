from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.product import ProductResponse
from app.customer.services.wishlist_service import (
    get_wishlist,
    add_to_wishlist,
    remove_from_wishlist
)

router = APIRouter(prefix="/wishlist", tags=["Wishlist"])


@router.get("/", response_model=list[ProductResponse])
def list_wishlist(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_wishlist(db, current_user.id)


@router.post("/{product_id}", response_model=ProductResponse)
def add_wishlist_item(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return add_to_wishlist(db, current_user.id, product_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.delete("/{product_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_wishlist_item(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        remove_from_wishlist(db, current_user.id, product_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))