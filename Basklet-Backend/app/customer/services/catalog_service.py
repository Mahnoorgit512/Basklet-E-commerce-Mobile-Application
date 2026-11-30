from decimal import Decimal
from sqlalchemy import select, or_, func
from sqlalchemy.orm import Session
from app.customer.models.product import Product

def get_products(
    db: Session,
    search: str | None = None,
    category_id: int | None = None,
    min_price: Decimal | None = None,
    max_price: Decimal | None = None,
    sort_by: str = "newest",
    page: int = 1,
    page_size: int = 20
):
    if page < 1:
        raise ValueError("Page must be at least 1.")

    if page_size < 1 or page_size > 100:
        raise ValueError("Page size must be between 1 and 100.")

    if min_price is not None and min_price < 0:
        raise ValueError("Minimum price cannot be negative.")

    if max_price is not None and max_price < 0:
        raise ValueError("Maximum price cannot be negative.")

    if min_price is not None and max_price is not None:
        if min_price > max_price:
            raise ValueError("Minimum price cannot exceed maximum price.")

    sort_options = {
        "newest": Product.created_at.desc(),
        "price_low": Product.price.asc(),
        "price_high": Product.price.desc(),
        "name": Product.name.asc()
    }

    if sort_by not in sort_options:
        raise ValueError("Invalid sorting option.")

    query = select(Product).where(Product.is_active == True)

    if search and search.strip():
        search_term = f"%{search.strip()}%"
        query = query.where(
            or_(
                Product.name.ilike(search_term),
                Product.description.ilike(search_term)
            )
        )

    if category_id is not None:
        query = query.where(Product.category_id == category_id)

    if min_price is not None:
        query = query.where(Product.price >= min_price)

    if max_price is not None:
        query = query.where(Product.price <= max_price)

    total = db.scalar(
        select(func.count()).select_from(query.subquery())
    ) or 0

    query = query.order_by(sort_options[sort_by])

    offset = (page - 1) * page_size

    products = db.scalars(
        query.offset(offset).limit(page_size)
    ).all()

    return {
        "items": products,
        "total": total,
        "page": page,
        "page_size": page_size,
        "total_pages": (total + page_size - 1) // page_size
    }