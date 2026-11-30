
from pathlib import Path
from uuid import uuid4

from fastapi import (
    APIRouter,
    Depends,
    Query,
    UploadFile,
    File,
    HTTPException,
)
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_seller
from app.customer.models.users import User

from app.seller.schemas.products import (
    SellerProductCreate,
    SellerProductUpdate,
    SellerProductStatusUpdate,
    SellerProductResponse,
    SellerProductListResponse,
)

from app.seller.services.product_services import (
    get_seller_products,
    get_seller_product,
    create_seller_product,
    update_seller_product,
    update_seller_product_status,
    delete_seller_product,
)


router = APIRouter(
    prefix="/seller/products",
    tags=["Seller Products"],
)

UPLOAD_DIR = Path("uploads/products")
ALLOWED_TYPES = {
    "image/jpeg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp",
}
MAX_FILE_SIZE = 5 * 1024 * 1024


@router.post("/upload-image")
async def upload_product_image(
    file: UploadFile = File(...),
    current_seller: User = Depends(get_current_seller),
):
    if file.content_type not in ALLOWED_TYPES:
        raise HTTPException(
            status_code=400,
            detail="Only JPG, PNG, and WEBP images are allowed.",
        )

    image_data = await file.read()

    if not image_data:
        raise HTTPException(
            status_code=400,
            detail="The uploaded image is empty.",
        )

    if len(image_data) > MAX_FILE_SIZE:
        raise HTTPException(
            status_code=400,
            detail="Image size must not exceed 5 MB.",
        )

    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

    extension = ALLOWED_TYPES[file.content_type]
    filename = f"{uuid4().hex}{extension}"
    file_path = UPLOAD_DIR / filename

    with file_path.open("wb") as image_file:
        image_file.write(image_data)

    return {
        "image_url": f"/uploads/products/{filename}",
        "message": "Product image uploaded successfully.",
    }


@router.get("/", response_model=SellerProductListResponse)
def list_my_products(
    search: str | None = None,
    is_active: bool | None = None,
    page: int = Query(1, ge=1),
    page_size: int = Query(10, ge=1, le=100),
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return get_seller_products(
        db=db,
        seller=current_seller,
        search=search,
        is_active=is_active,
        page=page,
        page_size=page_size,
    )


@router.post("/", response_model=SellerProductResponse, status_code=201)
def add_product(
    product_data: SellerProductCreate,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return create_seller_product(
        db=db,
        seller=current_seller,
        product_data=product_data,
    )


@router.get("/{product_id}", response_model=SellerProductResponse)
def product_details(
    product_id: int,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return get_seller_product(
        db=db,
        seller=current_seller,
        product_id=product_id,
    )


@router.put("/{product_id}", response_model=SellerProductResponse)
def edit_product(
    product_id: int,
    product_data: SellerProductUpdate,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return update_seller_product(
        db=db,
        seller=current_seller,
        product_id=product_id,
        product_data=product_data,
    )


@router.patch("/{product_id}/status", response_model=SellerProductResponse)
def change_product_status(
    product_id: int,
    status_data: SellerProductStatusUpdate,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return update_seller_product_status(
        db=db,
        seller=current_seller,
        product_id=product_id,
        is_active=status_data.is_active,
    )


@router.delete("/{product_id}")
def remove_product(
    product_id: int,
    db: Session = Depends(get_db),
    current_seller: User = Depends(get_current_seller),
):
    return delete_seller_product(
        db=db,
        seller=current_seller,
        product_id=product_id,
    )
