
from sqlalchemy import select, func
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError

from app.customer.models.category import Category
from app.customer.models.product import Product


def category_product_count(db: Session, category_id: int) -> int:
    return db.scalar(
        select(func.count(Product.id)).where(
            Product.category_id == category_id
        )
    ) or 0


def get_admin_categories(db: Session, search: str = ""):
    query = (
        select(
            Category,
            func.count(Product.id).label("product_count"),
        )
        .outerjoin(Product, Product.category_id == Category.id)
        .group_by(Category.id)
    )

    if search.strip():
        query = query.where(
            Category.name.ilike(f"%{search.strip()}%")
        )

    rows = db.execute(
        query.order_by(Category.created_at.desc())
    ).all()

    items = [
        {
            "id": category.id,
            "name": category.name,
            "description": category.description,
            "image_url": category.image_url,
            "is_active": category.is_active,
            "created_at": category.created_at,
            "product_count": count,
        }
        for category, count in rows
    ]

    return {
        "items": items,
        "total": len(items),
    }


def get_admin_category_details(db: Session, category_id: int):
    category = db.get(Category, category_id)

    if not category:
        return None

    return {
        "id": category.id,
        "name": category.name,
        "description": category.description,
        "image_url": category.image_url,
        "is_active": category.is_active,
        "created_at": category.created_at,
        "product_count": category_product_count(db, category_id),
    }


def create_admin_category(db: Session, data):
    existing = db.scalar(
        select(Category).where(
            func.lower(Category.name) == data.name.strip().lower()
        )
    )

    if existing:
        raise ValueError("A category with this name already exists")

    category = Category(
        name=data.name.strip(),
        description=data.description,
        image_url=data.image_url,
    )

    db.add(category)

    try:
        db.commit()
        db.refresh(category)
    except IntegrityError:
        db.rollback()
        raise ValueError("A category with this name already exists")

    return get_admin_category_details(db, category.id)


def update_admin_category(db: Session, category_id: int, data):
    category = db.get(Category, category_id)

    if not category:
        return None

    existing = db.scalar(
        select(Category).where(
            func.lower(Category.name) == data.name.strip().lower(),
            Category.id != category_id,
        )
    )

    if existing:
        raise ValueError("Another category already uses this name")

    category.name = data.name.strip()
    category.description = data.description
    category.image_url = data.image_url

    try:
        db.commit()
        db.refresh(category)
    except IntegrityError:
        db.rollback()
        raise ValueError("A category with this name already exists")

    return get_admin_category_details(db, category_id)


def update_admin_category_status(
    db: Session,
    category_id: int,
    is_active: bool,
):
    category = db.get(Category, category_id)

    if not category:
        return None

    category.is_active = is_active
    db.commit()
    db.refresh(category)

    return get_admin_category_details(db, category_id)


def delete_admin_category(db: Session, category_id: int):
    category = db.get(Category, category_id)

    if not category:
        return False

    count = category_product_count(db, category_id)

    if count > 0:
        raise ValueError(
            f"Cannot delete this category because {count} product(s) are assigned to it. "
            "Move those products to another category first."
        )

    db.delete(category)
    db.commit()

    return True
