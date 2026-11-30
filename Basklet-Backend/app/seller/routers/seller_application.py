from fastapi import APIRouter, Depends, status,HTTPException
from sqlalchemy.orm import Session
from app.core.dependencies import get_db, get_current_user,get_current_seller
from app.customer.models.users import User
from app.seller.schemas.seller_application import (
    SellerApplicationCreate,
    SellerApplicationResponse,
)
from app.seller.services.seller_application_service import (
    get_user_application,
    submit_application,
    resubmit_application,
)
from app.seller.schemas.seller_profile import (
    SellerProfileUpdate,
    SellerProfileResponse,
)
from app.seller.services.seller_application_service import (
    update_seller_profile,
)
from app.seller.services.seller_application_service import get_user_application

router = APIRouter(
    prefix="/seller/applications",
    tags=["Seller Applications"]
)


@router.post(
    "/",
    response_model=SellerApplicationResponse,
    status_code=status.HTTP_201_CREATED
)
def create_seller_application(
    data: SellerApplicationCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    return submit_application(
        db,
        current_user.id,
        data
    )


@router.get(
    "/me",
    response_model=SellerApplicationResponse
)
def my_seller_application(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    application = get_user_application(
        db,
        current_user.id
    )

    if not application:
        from fastapi import HTTPException
        raise HTTPException(
            status_code=404,
            detail="You have not submitted a seller application."
        )

    return application


@router.put(
    "/me",
    response_model=SellerApplicationResponse
)
def update_rejected_application(
    data: SellerApplicationCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    return resubmit_application(
        db,
        current_user.id,
        data
    )


@router.get(
    "/profile",
    response_model=SellerProfileResponse,
)
def get_seller_profile(
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    application = get_user_application(db, current_seller.id)

    if not application:
        raise HTTPException(
            status_code=404,
            detail="Seller profile not found",
        )

    return application


@router.patch(
    "/profile",
    response_model=SellerProfileResponse,
)
def edit_seller_profile(
    data: SellerProfileUpdate,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    try:
        application = update_seller_profile(
            db,
            current_seller.id,
            data,
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    if not application:
        raise HTTPException(
            status_code=404,
            detail="Seller profile not found",
        )

    return application
