from math import ceil

from fastapi import HTTPException, status
from sqlalchemy import select, func, or_
from sqlalchemy.orm import Session

from app.customer.models.product import Product
from app.customer.models.category import Category
from app.customer.models.users import User


def validate_category(db: Session, category_id: int | None):
    if category_id is None:
        return

    category = db.scalar(
        select(Category).where(
            Category.id == category_id,
            Category.is_active == True,
        )
    )

    if not category:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Active category not found.",
        )


def get_seller_products(
    db: Session,
    seller: User,
    search: str | None = None,
    is_active: bool | None = None,
    page: int = 1,
    page_size: int = 10,
):
    query = select(Product).where(
        Product.seller_id == seller.id
    )

    if search:
        search_term = f"%{search.strip()}%"
        query = query.where(
            or_(
                Product.name.ilike(search_term),
                Product.description.ilike(search_term),
            )
        )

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

    return {
        "items": products,
        "total": total,
        "page": page,
        "page_size": page_size,
        "total_pages": ceil(total / page_size) if total else 0,
    }


def get_seller_product(
    db: Session,
    seller: User,
    product_id: int,
):
    product = db.scalar(
        select(Product).where(
            Product.id == product_id,
            Product.seller_id == seller.id,
        )
    )

    if not product:
        raise HTTPException(
            status_code=404,
            detail="Product not found in your store.",
        )

    return product


def create_seller_product(
    db: Session,
    seller: User,
    product_data,
):
    validate_category(db, product_data.category_id)

    product = Product(
        seller_id=seller.id,
        category_id=product_data.category_id,
        name=product_data.name.strip(),
        description=product_data.description,
        price=product_data.price,
        stock_quantity=product_data.stock_quantity,
        image_url=product_data.image_url,
        is_active=True,
    )

    db.add(product)
    db.commit()
    db.refresh(product)

    return product


def update_seller_product(
    db: Session,
    seller: User,
    product_id: int,
    product_data,
):
    product = get_seller_product(db, seller, product_id)

    updates = product_data.model_dump(exclude_unset=True)

    if "category_id" in updates:
        validate_category(db, updates["category_id"])

    if "name" in updates and updates["name"] is not None:
        updates["name"] = updates["name"].strip()

    for field, value in updates.items():
        setattr(product, field, value)

    db.commit()
    db.refresh(product)

    return product


def update_seller_product_status(
    db: Session,
    seller: User,
    product_id: int,
    is_active: bool,
):
    product = get_seller_product(db, seller, product_id)

    product.is_active = is_active

    db.commit()
    db.refresh(product)

    return product


def delete_seller_product(
    db: Session,
    seller: User,
    product_id: int,
):
    product = get_seller_product(db, seller, product_id)

    # Deactivate instead of hard-deleting, preserving order history.
    product.is_active = False

    db.commit()

    return {"message": "Product removed from your active store."}