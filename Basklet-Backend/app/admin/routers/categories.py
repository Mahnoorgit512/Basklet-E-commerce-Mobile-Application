
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User

from app.admin.schemas.categories import (
    AdminCategoryCreate,
    AdminCategoryUpdate,
    AdminCategoryStatusUpdate,
    AdminCategoryListResponse,
    AdminCategoryDetailResponse,
)

from app.admin.services.category_services import (
    get_admin_categories,
    get_admin_category_details,
    create_admin_category,
    update_admin_category,
    update_admin_category_status,
    delete_admin_category,
)

router = APIRouter(
    prefix="/admin/categories",
    tags=["Admin Categories"],
)


@router.get("/", response_model=AdminCategoryListResponse)
def list_categories(
    search: str = "",
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    return get_admin_categories(db, search)


@router.post("/", response_model=AdminCategoryDetailResponse)
def create_category(
    data: AdminCategoryCreate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    try:
        return create_admin_category(db, data)
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))


@router.get("/{category_id}", response_model=AdminCategoryDetailResponse)
def category_details(
    category_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    category = get_admin_category_details(db, category_id)

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    return category


@router.put("/{category_id}", response_model=AdminCategoryDetailResponse)
def edit_category(
    category_id: int,
    data: AdminCategoryUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    try:
        category = update_admin_category(db, category_id, data)
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    return category


@router.patch("/{category_id}/status", response_model=AdminCategoryDetailResponse)
def change_category_status(
    category_id: int,
    data: AdminCategoryStatusUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    category = update_admin_category_status(
        db,
        category_id,
        data.is_active,
    )

    if not category:
        raise HTTPException(status_code=404, detail="Category not found")

    return category


@router.delete("/{category_id}")
def remove_category(
    category_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin),
):
    try:
        deleted = delete_admin_category(db, category_id)
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))

    if not deleted:
        raise HTTPException(status_code=404, detail="Category not found")

    return {"message": "Category deleted successfully"}
