
from sqlalchemy import select, delete
from sqlalchemy.orm import Session

from app.customer.models.category import Category
from app.customer.models.product import Product
from app.customer.models.customer_interest import CustomerInterest
from app.customer.models.customer_activity import CustomerActivity


def get_customer_interests(db: Session, user_id: int):
    rows = db.execute(
        select(
            Category.id,
            Category.name
        )
        .join(
            CustomerInterest,
            CustomerInterest.category_id == Category.id
        )
        .where(
            CustomerInterest.user_id == user_id,
            Category.is_active == True
        )
        .order_by(Category.name.asc())
    ).all()

    return [
        {
            "category_id": row.id,
            "category_name": row.name
        }
        for row in rows
    ]


def update_customer_interests(
    db: Session,
    user_id: int,
    category_ids: list[int]
):
    unique_ids = list(dict.fromkeys(category_ids))

    if unique_ids:
        categories = db.scalars(
            select(Category).where(
                Category.id.in_(unique_ids),
                Category.is_active == True
            )
        ).all()

        if len(categories) != len(unique_ids):
            raise ValueError(
                "One or more selected categories do not exist or are inactive."
            )

    try:
        db.execute(
            delete(CustomerInterest).where(
                CustomerInterest.user_id == user_id
            )
        )

        for category_id in unique_ids:
            db.add(
                CustomerInterest(
                    user_id=user_id,
                    category_id=category_id
                )
            )

        db.commit()

    except Exception:
        db.rollback()
        raise

    return get_customer_interests(db, user_id)


def record_customer_activity(
    db: Session,
    user_id: int,
    activity_type: str,
    product_id: int | None = None,
    category_id: int | None = None,
    search_query: str | None = None
):
    search_query = (
        search_query.strip()
        if search_query
        else None
    )

    if activity_type == "search":
        if not search_query:
            raise ValueError("Search query is required.")

        product_id = None
        category_id = None

    elif activity_type == "product_view":
        if product_id is None:
            raise ValueError("Product ID is required.")

        product = db.scalar(
            select(Product).where(
                Product.id == product_id,
                Product.is_active == True
            )
        )

        if not product:
            raise ValueError("Product not found.")

        category_id = product.category_id
        search_query = None

    elif activity_type == "category_view":
        if category_id is None:
            raise ValueError("Category ID is required.")

        category = db.scalar(
            select(Category).where(
                Category.id == category_id,
                Category.is_active == True
            )
        )

        if not category:
            raise ValueError("Category not found.")

        product_id = None
        search_query = None

    activity = CustomerActivity(
        user_id=user_id,
        activity_type=activity_type,
        product_id=product_id,
        category_id=category_id,
        search_query=search_query
    )

    db.add(activity)
    db.commit()
    db.refresh(activity)

    return activity
