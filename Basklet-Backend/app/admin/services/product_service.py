from math import ceil

from sqlalchemy.orm import Session
from sqlalchemy import select, func

from app.customer.models.product import Product
from app.admin.schemas.products import (
    AdminProductListItem,
    AdminProductListResponse,
    AdminProductDetailResponse,
)


def get_admin_products(
    db: Session,
    search: str = "",
    is_active: bool | None = None,
    page: int = 1,
    page_size: int = 10,
):
    query = select(Product)

    if search.strip():
        query = query.where(Product.name.ilike(f"%{search.strip()}%"))

    if is_active is not None:
        query = query.where(Product.is_active == is_active)

    total = db.scalar(
        select(func.count()).select_from(query.subquery())
    ) or 0

    products = db.scalars(
        query.order_by(Product.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    ).all()

    return AdminProductListResponse(
        items=[
            AdminProductListItem(
                id=product.id,
                name=product.name,
                price=product.price,
                stock_quantity=product.stock_quantity,
                category_id=product.category_id,
                image_url=product.image_url,
                is_active=product.is_active,
                created_at=product.created_at,
            )
            for product in products
        ],
        total=total,
        page=page,
        page_size=page_size,
        total_pages=ceil(total / page_size) if total else 0,
    )


def get_admin_product_details(
    db: Session,
    product_id: int,
):
    product = db.get(Product, product_id)

    if not product:
        return None

    return AdminProductDetailResponse(
        id=product.id,
        name=product.name,
        description=product.description,
        price=product.price,
        stock_quantity=product.stock_quantity,
        category_id=product.category_id,
        image_url=product.image_url,
        is_active=product.is_active,
        created_at=product.created_at,
    )


def update_admin_product_status(
    db: Session,
    product_id: int,
    is_active: bool,
):
    product = db.get(Product, product_id)

    if not product:
        return None

    product.is_active = is_active

    db.commit()
    db.refresh(product)

    return get_admin_product_details(db, product_id)