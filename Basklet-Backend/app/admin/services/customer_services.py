from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.customer.models.users import User
from app.customer.models.order import Order


def get_customers(
    db: Session,
    search: str | None,
    is_active: bool | None,
    page: int,
    page_size: int,
):
    order_stats = (
        select(
            Order.user_id.label("user_id"),
            func.count(Order.id).label("total_orders"),
            func.coalesce(func.sum(Order.total), 0).label("total_spent"),
        )
        .group_by(Order.user_id)
        .subquery()
    )

    query = (
        db.query(
            User,
            func.coalesce(order_stats.c.total_orders, 0).label("total_orders"),
            func.coalesce(order_stats.c.total_spent, 0).label("total_spent"),
        )
        .outerjoin(order_stats, User.id == order_stats.c.user_id)
        .filter(User.role == "customer")
    )

    if search:
        query = query.filter(User.email.ilike(f"%{search.strip()}%"))

    if is_active is not None:
        query = query.filter(User.is_active == is_active)

    total = query.count()

    rows = (
        query
        .order_by(User.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
        .all()
    )

    items = []

    for user, total_orders, total_spent in rows:
        items.append({
            "id": user.id,
            "email": user.email,
            "is_active": user.is_active,
            "is_verified": user.is_verified,
            "created_at": user.created_at,
            "total_orders": total_orders,
            "total_spent": total_spent,
        })

    return {
        "items": items,
        "total": total,
        "page": page,
        "page_size": page_size,
        "total_pages": (total + page_size - 1) // page_size,
    }


def get_customer_details(db: Session, customer_id: int):
    customer = db.scalar(
        select(User).where(
            User.id == customer_id,
            User.role == "customer",
        )
    )

    if not customer:
        return None

    orders = db.scalars(
        select(Order)
        .where(Order.user_id == customer_id)
        .order_by(Order.created_at.desc())
    ).all()

    total_spent = sum(
        (order.total for order in orders),
        start=0,
    )

    return {
        "id": customer.id,
        "email": customer.email,
        "is_active": customer.is_active,
        "is_verified": customer.is_verified,
        "created_at": customer.created_at,
        "total_orders": len(orders),
        "total_spent": total_spent,
        "orders": orders,
    }


def update_customer_status(
    db: Session,
    customer_id: int,
    is_active: bool,
):
    customer = db.scalar(
        select(User).where(
            User.id == customer_id,
            User.role == "customer",
        )
    )

    if not customer:
        return None

    customer.is_active = is_active
    db.commit()
    db.refresh(customer)

    return get_customer_details(db, customer_id)