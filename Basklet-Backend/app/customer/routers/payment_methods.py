from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.payment_method import (
    PaymentMethodCreate,
    PaymentMethodResponse
)
from app.customer.services.payment_method_service import (
    get_payment_methods,
    create_payment_method,
    set_default_payment_method,
    delete_payment_method
)

router = APIRouter(
    prefix="/payment-methods",
    tags=["Payment Methods"]
)


@router.get("/", response_model=list[PaymentMethodResponse])
def list_payment_methods(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_payment_methods(db, current_user.id)


@router.post(
    "/",
    response_model=PaymentMethodResponse,
    status_code=status.HTTP_201_CREATED
)
def add_payment_method(
    data: PaymentMethodCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return create_payment_method(db, current_user.id, data)


@router.patch(
    "/{payment_method_id}/default",
    response_model=PaymentMethodResponse
)
def make_default_payment_method(
    payment_method_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return set_default_payment_method(
            db,
            current_user.id,
            payment_method_id
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.delete(
    "/{payment_method_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def remove_payment_method(
    payment_method_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        delete_payment_method(
            db,
            current_user.id,
            payment_method_id
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))