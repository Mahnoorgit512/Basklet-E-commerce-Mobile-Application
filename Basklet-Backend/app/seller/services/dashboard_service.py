
from sqlalchemy import select, func, and_
from sqlalchemy.orm import Session

from app.customer.models.product import Product
from app.customer.models.order import Order
from app.customer.models.order_item import OrderItem


def get_seller_dashboard_analytics(db: Session, seller_id: int):
    # Product statistics
    total_products = db.scalar(
        select(func.count(Product.id)).where(
            Product.seller_id == seller_id
        )
    ) or 0

    active_products = db.scalar(
        select(func.count(Product.id)).where(
            Product.seller_id == seller_id,
            Product.is_active.is_(True),
        )
    ) or 0

    low_stock_products = db.scalar(
        select(func.count(Product.id)).where(
            Product.seller_id == seller_id,
            Product.stock_quantity > 0,
            Product.stock_quantity <= 5,
        )
    ) or 0

    out_of_stock_products = db.scalar(
        select(func.count(Product.id)).where(
            Product.seller_id == seller_id,
            Product.stock_quantity == 0,
        )
    ) or 0

    # Orders containing this seller's products
    seller_order_query = (
        select(Order.id)
        .join(OrderItem, OrderItem.order_id == Order.id)
        .join(Product, Product.id == OrderItem.product_id)
        .where(Product.seller_id == seller_id)
        .distinct()
    )

    total_orders = db.scalar(
        select(func.count()).select_from(
            seller_order_query.subquery()
        )
    ) or 0

    pending_orders = db.scalar(
        select(func.count()).select_from(
            seller_order_query
            .where(func.lower(Order.status) == "pending")
            .subquery()
        )
    ) or 0

    # Sales from this seller's own order items.
    # Cancelled orders are excluded.
    total_sales = db.scalar(
        select(func.coalesce(func.sum(OrderItem.subtotal), 0))
        .join(Order, Order.id == OrderItem.order_id)
        .join(Product, Product.id == OrderItem.product_id)
        .where(
            Product.seller_id == seller_id,
            func.lower(Order.status) != "cancelled",
        )
    ) or 0

    return {
        "total_products": total_products,
        "active_products": active_products,
        "total_orders": total_orders,
        "pending_orders": pending_orders,
        "total_sales": total_sales,
        "low_stock_products": low_stock_products,
        "out_of_stock_products": out_of_stock_products,
    }
