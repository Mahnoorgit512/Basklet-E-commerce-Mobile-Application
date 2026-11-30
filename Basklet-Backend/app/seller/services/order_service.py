
from math import ceil

from sqlalchemy import select, func, and_
from sqlalchemy.orm import Session

from app.customer.models.order import Order
from app.customer.models.order_item import OrderItem
from app.customer.models.product import Product
from app.seller.models.seller_fulfillment import SellerFulfillment


def get_seller_orders(
    db: Session,
    seller_id: int,
    page: int = 1,
    page_size: int = 10,
    status: str | None = None,
):
    order_ids_query = (
        select(Order.id)
        .join(OrderItem, OrderItem.order_id == Order.id)
        .join(Product, Product.id == OrderItem.product_id)
        .outerjoin(
            SellerFulfillment,
            and_(
                SellerFulfillment.order_id == Order.id,
                SellerFulfillment.seller_id == seller_id,
            ),
        )
        .where(Product.seller_id == seller_id)
        .distinct()
    )

    if status:
        order_ids_query = order_ids_query.where(
            func.lower(SellerFulfillment.status) == status.lower()
        )

    total = db.scalar(
        select(func.count()).select_from(order_ids_query.subquery())
    ) or 0

    order_ids = db.scalars(
        order_ids_query
        .order_by(Order.id.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    ).all()

    results = []

    for order_id in order_ids:
        order = db.get(Order, order_id)

        fulfillment = db.scalar(
            select(SellerFulfillment).where(
                SellerFulfillment.order_id == order_id,
                SellerFulfillment.seller_id == seller_id,
            )
        )

        seller_items = db.execute(
            select(OrderItem)
            .join(Product, Product.id == OrderItem.product_id)
            .where(
                OrderItem.order_id == order_id,
                Product.seller_id == seller_id,
            )
        ).scalars().all()

        items = []
        seller_subtotal = 0

        for item in seller_items:
            item_subtotal = item.subtotal
            seller_subtotal += item_subtotal

            items.append({
                "product_id": item.product_id,
                "product_name": item.product_name,
                "image_url": item.image_url,
                "price": item.price,
                "quantity": item.quantity,
                "subtotal": item_subtotal,
            })

        results.append({
            "order_id": order.id,
            "status": (
                fulfillment.status
                if fulfillment
                else order.status.lower().replace(" ", "_")
            ),
            "order_status": order.status,
            "payment_status": order.payment_status,
            "created_at": order.created_at,
            "seller_subtotal": seller_subtotal,
            "items": items,
        })

    return {
        "items": results,
        "total": total,
        "page": page,
        "page_size": page_size,
        "total_pages": ceil(total / page_size) if total else 0,
    }


def get_seller_order_details(
    db: Session,
    seller_id: int,
    order_id: int,
):
    order = db.get(Order, order_id)

    if not order:
        return None

    seller_items = db.execute(
        select(OrderItem)
        .join(Product, Product.id == OrderItem.product_id)
        .where(
            OrderItem.order_id == order_id,
            Product.seller_id == seller_id,
        )
    ).scalars().all()

    if not seller_items:
        return None

    fulfillment = db.scalar(
        select(SellerFulfillment).where(
            SellerFulfillment.order_id == order_id,
            SellerFulfillment.seller_id == seller_id,
        )
    )

    items = []
    seller_subtotal = 0

    for item in seller_items:
        seller_subtotal += item.subtotal

        items.append({
            "product_id": item.product_id,
            "product_name": item.product_name,
            "image_url": item.image_url,
            "price": item.price,
            "quantity": item.quantity,
            "subtotal": item.subtotal,
        })

    return {
        "order_id": order.id,
        "status": (
            fulfillment.status
            if fulfillment
            else order.status.lower().replace(" ", "_")
        ),
        "order_status": order.status,
        "payment_status": order.payment_status,
        "created_at": order.created_at,
        "seller_subtotal": seller_subtotal,
        "items": items,
    }
