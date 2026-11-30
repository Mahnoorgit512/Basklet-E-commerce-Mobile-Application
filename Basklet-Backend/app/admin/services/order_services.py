
from fastapi import HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import or_

from app.customer.models.order import Order
from app.customer.models.order_item import OrderItem
from app.customer.models.order_status_history import OrderStatusHistory
from app.customer.models.product import Product
from app.customer.models.users import User
from app.customer.services.notification_service import create_notification
from app.seller.models.seller_fulfillment import SellerFulfillment


ORDER_STATUSES = [
    "Pending",
    "Confirmed",
    "Processing",
    "Shipped",
    "Out for Delivery",
    "Delivered",
    "Rejected",
    "Partially Completed",
    "Partially Rejected",
    "Partially Delivered",
    "Partially Shipped",
    "Cancelled",
]


def get_admin_orders(
    db: Session,
    search: str | None = None,
    status: str | None = None,
    payment_status: str | None = None,
    page: int = 1,
    page_size: int = 10,
):
    query = (
        db.query(Order, User.email)
        .join(User, User.id == Order.user_id)
    )

    if search:
        term = f"%{search.strip()}%"
        query = query.filter(
            or_(
                Order.order_number.ilike(term),
                Order.full_name.ilike(term),
                Order.phone.ilike(term),
                User.email.ilike(term),
            )
        )

    if status:
        query = query.filter(Order.status == status)

    if payment_status:
        query = query.filter(Order.payment_status == payment_status)

    total = query.count()

    rows = (
        query.order_by(Order.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
        .all()
    )

    items = [
        {
            "id": order.id,
            "order_number": order.order_number,
            "customer_name": order.full_name,
            "phone": order.phone,
            "total": order.total,
            "status": order.status,
            "payment_type": order.payment_type,
            "payment_status": order.payment_status,
            "created_at": order.created_at,
        }
        for order, email in rows
    ]

    return {
        "items": items,
        "total": total,
        "page": page,
        "page_size": page_size,
        "total_pages": (
            (total + page_size - 1) // page_size
        ),
    }


def get_admin_order_details(
    db: Session,
    order_id: int,
):
    order = db.query(Order).filter(
        Order.id == order_id
    ).first()

    if not order:
        raise HTTPException(
            status_code=404,
            detail="Order not found",
        )

    items = (
        db.query(OrderItem)
        .filter(OrderItem.order_id == order.id)
        .all()
    )

    history = (
        db.query(OrderStatusHistory)
        .filter(OrderStatusHistory.order_id == order.id)
        .order_by(OrderStatusHistory.created_at.asc())
        .all()
    )

    return {
        "id": order.id,
        "order_number": order.order_number,
        "user_id": order.user_id,
        "full_name": order.full_name,
        "phone": order.phone,
        "address_line": order.address_line,
        "city": order.city,
        "state": order.state,
        "postal_code": order.postal_code,
        "subtotal": order.subtotal,
        "delivery_fee": order.delivery_fee,
        "total": order.total,
        "payment_type": order.payment_type,
        "payment_status": order.payment_status,
        "status": order.status,
        "cancellation_reason": order.cancellation_reason,
        "created_at": order.created_at,
        "updated_at": order.updated_at,
        "items": items,
        "history": history,
        "payment_method_id": order.payment_method_id,
    }


def update_admin_order_status(
    db: Session,
    order_id: int,
    new_status: str,
):
    # Admins can cancel orders. Other delivery statuses are
    # calculated automatically from seller fulfillment progress.
    if new_status != "Cancelled":
        raise HTTPException(
            status_code=400,
            detail=(
                "Order delivery status is managed automatically "
                "from seller fulfillment progress. "
                "Admins can only cancel orders."
            ),
        )

    try:
        order = (
            db.query(Order)
            .filter(Order.id == order_id)
            .with_for_update()
            .first()
        )

        if not order:
            raise HTTPException(
                status_code=404,
                detail="Order not found",
            )

        if order.status.lower() == "cancelled":
            raise HTTPException(
                status_code=400,
                detail="This order is already cancelled",
            )

        # Restore stock for all products in the order.
        items = (
            db.query(OrderItem)
            .filter(OrderItem.order_id == order.id)
            .all()
        )

        for item in items:
            if item.product_id is not None:
                product = (
                    db.query(Product)
                    .filter(Product.id == item.product_id)
                    .with_for_update()
                    .first()
                )

                if product:
                    product.stock_quantity += item.quantity

        # Cancel all seller fulfillments.
        fulfillments = (
            db.query(SellerFulfillment)
            .filter(
                SellerFulfillment.order_id == order.id
            )
            .with_for_update()
            .all()
        )

        for fulfillment in fulfillments:
            fulfillment.status = "cancelled"

        order.status = "Cancelled"
        order.cancellation_reason = (
            "Cancelled by administrator"
        )

        db.add(
            OrderStatusHistory(
                order_id=order.id,
                status="Cancelled",
                description="Order cancelled by administrator.",
            )
        )

        create_notification(
            db=db,
            user_id=order.user_id,
            title="Order Cancelled",
            message=(
                f"Your order {order.order_number} "
                "has been cancelled by the administrator."
            ),
            notification_type="order",
            related_order_id=order.id,
        )

        db.commit()

        return get_admin_order_details(db, order_id)

    except HTTPException:
        db.rollback()
        raise

    except Exception:
        db.rollback()
        raise
