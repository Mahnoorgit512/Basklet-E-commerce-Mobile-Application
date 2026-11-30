
from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.dependencies import get_db
from app.customer.models.category import Category
from app.customer.models.product import Product
from app.customer.schemas.category import CategoryCreate, CategoryResponse
from app.customer.schemas.product import ProductCreate, ProductResponse
from app.customer.services.catalog_service import get_products

router = APIRouter(
    prefix="/catalog",
    tags=["Catalog"]
)


@router.get("/categories", response_model=list[CategoryResponse])
def list_categories(
    db: Session = Depends(get_db)
):
    return db.scalars(
        select(Category)
        .where(Category.is_active == True)
        .order_by(Category.name.asc())
    ).all()


@router.post("/categories", response_model=CategoryResponse)
def add_category(
    data: CategoryCreate,
    db: Session = Depends(get_db)
):
    category = Category(**data.model_dump())
    db.add(category)
    db.commit()
    db.refresh(category)
    return category


@router.get("/products")
def list_products(
    search: str | None = Query(default=None),
    category_id: int | None = Query(default=None, ge=1),
    min_price: Decimal | None = Query(default=None, ge=0),
    max_price: Decimal | None = Query(default=None, ge=0),
    sort_by: str = Query(
        default="newest",
        pattern="^(newest|price_low|price_high|name)$"
    ),
    page: int = Query(default=1, ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    db: Session = Depends(get_db)
):
    if min_price is not None and max_price is not None:
        if min_price > max_price:
            raise HTTPException(
                status_code=400,
                detail="Minimum price cannot exceed maximum price."
            )

    return get_products(
        db=db,
        search=search,
        category_id=category_id,
        min_price=min_price,
        max_price=max_price,
        sort_by=sort_by,
        page=page,
        page_size=page_size
    )


@router.get("/products/{product_id}", response_model=ProductResponse)
def product_details(
    product_id: int,
    db: Session = Depends(get_db)
):
    product = db.scalar(
        select(Product).where(
            Product.id == product_id,
            Product.is_active == True
        )
    )

    if product is None:
        raise HTTPException(
            status_code=404,
            detail="Product not found."
        )

    return product


@router.post("/products", response_model=ProductResponse)
def add_product(
    data: ProductCreate,
    db: Session = Depends(get_db)
):
    product = Product(**data.model_dump())
    db.add(product)
    db.commit()
    db.refresh(product)
    return product
