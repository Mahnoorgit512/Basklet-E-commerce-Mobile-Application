
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin

from app.customer.schemas.banner import (
    BannerCreate,
    BannerUpdate,
    BannerResponse,
)

from app.customer.services.banner_service import (
    get_active_banners,
    get_all_banners,
    create_banner,
    update_banner,
    delete_banner,
)


router = APIRouter(
    prefix="/banners",
    tags=["Banners"]
)


# Public: Customer app sees active banners only.
@router.get("/", response_model=list[BannerResponse])
def list_active_banners(
    db: Session = Depends(get_db)
):
    return get_active_banners(db)


# Admin: View all banners.
@router.get("/admin", response_model=list[BannerResponse])
def list_all_banners(
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin),
):
    return get_all_banners(db)


# Admin: Create banner.
@router.post(
    "/",
    response_model=BannerResponse,
    status_code=status.HTTP_201_CREATED
)
def add_banner(
    data: BannerCreate,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin),
):
    return create_banner(db, data)


# Admin: Update banner.
@router.put("/{banner_id}", response_model=BannerResponse)
def edit_banner(
    banner_id: int,
    data: BannerUpdate,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin),
):
    try:
        return update_banner(db, banner_id, data)
    except ValueError as error:
        raise HTTPException(
            status_code=404,
            detail=str(error)
        )


# Admin: Delete banner.
@router.delete(
    "/{banner_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def remove_banner(
    banner_id: int,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin),
):
    try:
        delete_banner(db, banner_id)
    except ValueError as error:
        raise HTTPException(
            status_code=404,
            detail=str(error)
        )
