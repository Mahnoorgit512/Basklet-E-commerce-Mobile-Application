
from decimal import Decimal
from sqlalchemy import select, func
from sqlalchemy.orm import Session
from app.customer.models.users import User
from app.customer.models.product import Product
from app.customer.models.order import Order
from app.customer.models.category import Category


def get_dashboard_data(db: Session):

    total_customers = db.scalar(
        select(func.count(User.id)).where(User.role == "customer")
    ) or 0

    total_sellers = db.scalar(
        select(func.count(User.id)).where(User.role == "seller")
    ) or 0

    total_products = db.scalar(
        select(func.count(Product.id))
    ) or 0

    active_products = db.scalar(
        select(func.count(Product.id)).where(Product.is_active.is_(True))
    ) or 0

    total_categories = db.scalar(
        select(func.count(Category.id))
    ) or 0

    total_orders = db.scalar(
        select(func.count(Order.id))
    ) or 0

    pending_orders = db.scalar(
        select(func.count(Order.id)).where(
            func.lower(Order.status) == "pending"
        )
    ) or 0

    paid_order_total = db.scalar(
        select(func.coalesce(func.sum(Order.total), 0)).where(
            func.lower(Order.payment_status) == "paid"
        )
    ) or Decimal("0.00")

    recent_order_rows = db.execute(
        select(Order, User.email)
        .join(User, User.id == Order.user_id)
        .order_by(Order.created_at.desc())
        .limit(5)
    ).all()

    recent_orders = []

    for order, customer_email in recent_order_rows:
        recent_orders.append({
            "id": order.id,
            "order_number": order.order_number,
            "full_name": order.full_name,
            "total": order.total,
            "status": order.status,
            "payment_status": order.payment_status,
            "created_at": order.created_at,
            "customer_email": customer_email
        })

    return {
        "stats": {
            "total_customers": total_customers,
            "total_sellers": total_sellers,
            "total_products": total_products,
            "active_products": active_products,
            "total_categories": total_categories,
            "total_orders": total_orders,
            "pending_orders": pending_orders,
            "paid_order_total": paid_order_total
        },
        "recent_orders": recent_orders
    }
