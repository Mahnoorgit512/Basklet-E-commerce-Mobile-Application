from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.address import (
    AddressCreate,
    AddressUpdate,
    AddressResponse
)
from app.customer.services.address_service import (
    get_addresses,
    create_address,
    update_address,
    set_default_address,
    delete_address
)

router = APIRouter(prefix="/addresses", tags=["Addresses"])


@router.get("/", response_model=list[AddressResponse])
def list_addresses(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_addresses(db, current_user.id)


@router.post(
    "/",
    response_model=AddressResponse,
    status_code=status.HTTP_201_CREATED
)
def add_address(
    data: AddressCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return create_address(db, current_user.id, data)


@router.put("/{address_id}", response_model=AddressResponse)
def edit_address(
    address_id: int,
    data: AddressUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return update_address(
            db,
            current_user.id,
            address_id,
            data
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.patch("/{address_id}/default", response_model=AddressResponse)
def make_default_address(
    address_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return set_default_address(
            db,
            current_user.id,
            address_id
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.delete(
    "/{address_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def remove_address(
    address_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        delete_address(db, current_user.id, address_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))