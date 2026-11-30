
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.customer.models.order import Order
from app.customer.models.order_item import OrderItem
from app.customer.models.product import Product
from app.customer.services.tracking_service import add_tracking_event
from app.seller.models.seller_fulfillment import SellerFulfillment


ALLOWED_TRANSITIONS = {
    "pending": ["accepted", "rejected"],
    "accepted": ["processing"],
    "processing": ["shipped"],
    "shipped": ["delivered"],
    "rejected": [],
    "delivered": [],
    "cancelled": [],
}

STATUS_PRIORITY = {
    "pending": 0,
    "accepted": 1,
    "processing": 2,
    "shipped": 3,
    "delivered": 4,
}


def get_seller_fulfillment(
    db: Session,
    seller_id: int,
    order_id: int,
):
    order = db.get(Order, order_id)

    if order is None:
        raise ValueError("Order not found.")

    seller_has_items = db.scalar(
        select(OrderItem.id)
        .join(Product, Product.id == OrderItem.product_id)
        .where(
            OrderItem.order_id == order_id,
            Product.seller_id == seller_id,
        )
        .limit(1)
    )

    if seller_has_items is None:
        raise ValueError("This order does not contain your products.")

    fulfillment = db.scalar(
        select(SellerFulfillment).where(
            SellerFulfillment.order_id == order_id,
            SellerFulfillment.seller_id == seller_id,
        )
    )

    if fulfillment is None:
        raise ValueError(
            "No fulfillment record exists for this order. "
            "This may be an older order placed before fulfillment tracking."
        )

    items = db.execute(
        select(OrderItem)
        .join(Product, Product.id == OrderItem.product_id)
        .where(
            OrderItem.order_id == order_id,
            Product.seller_id == seller_id,
        )
    ).scalars().all()

    return {
        "fulfillment_id": fulfillment.id,
        "order_id": order.id,
        "order_number": order.order_number,
        "order_status": order.status,
        "payment_type": order.payment_type,
        "payment_status": order.payment_status,
        "seller_status": fulfillment.status,
        "cod_payment_status": fulfillment.cod_payment_status or "pending",
        "rejection_reason": fulfillment.rejection_reason,
        "courier_name": fulfillment.courier_name,
        "tracking_number": fulfillment.tracking_number,
        "created_at": fulfillment.created_at,
        "updated_at": fulfillment.updated_at,
        "items": [
            {
                "product_id": item.product_id,
                "product_name": item.product_name,
                "image_url": item.image_url,
                "price": item.price,
                "quantity": item.quantity,
                "subtotal": item.subtotal,
            }
            for item in items
        ],
        "seller_subtotal": sum(
            (item.subtotal for item in items),
            start=0,
        ),
    }


def calculate_order_status(fulfillments):
    statuses = [
        (row.status or "pending").lower().strip()
        for row in fulfillments
    ]

    if not statuses:
        return "pending"

    if all(status == "delivered" for status in statuses):
        return "completed"

    active_statuses = [
        status for status in statuses
        if status not in {"rejected", "cancelled"}
    ]

    if not active_statuses:
        return "rejected"

    return max(
        active_statuses,
        key=lambda status: STATUS_PRIORITY.get(status, 0),
    )


def update_seller_fulfillment(
    db: Session,
    seller_id: int,
    order_id: int,
    data,
):
    try:
        order = db.scalar(
            select(Order)
            .where(Order.id == order_id)
            .with_for_update()
        )

        if order is None:
            raise ValueError("Order not found.")

        fulfillment = db.scalar(
            select(SellerFulfillment)
            .where(
                SellerFulfillment.order_id == order_id,
                SellerFulfillment.seller_id == seller_id,
            )
            .with_for_update()
        )

        if fulfillment is None:
            raise ValueError(
                "Fulfillment record not found for this seller and order."
            )

        if (order.status or "").lower() == "cancelled":
            raise ValueError(
                "This customer order has already been cancelled."
            )

        new_status = data.status.lower().strip()
        current_status = (
            fulfillment.status or "pending"
        ).lower().strip()

        allowed = ALLOWED_TRANSITIONS.get(current_status, [])

        if new_status not in allowed:
            raise ValueError(
                f"Cannot change fulfillment from "
                f"{current_status} to {new_status}."
            )

        if new_status == "rejected":
            if not data.rejection_reason or not data.rejection_reason.strip():
                raise ValueError("A rejection reason is required.")

            fulfillment.rejection_reason = data.rejection_reason.strip()

        if new_status == "shipped":
            if not data.courier_name or not data.courier_name.strip():
                raise ValueError(
                    "Courier name is required when shipping an order."
                )

            if not data.tracking_number or not data.tracking_number.strip():
                raise ValueError(
                    "Tracking number is required when shipping an order."
                )

            fulfillment.courier_name = data.courier_name.strip()
            fulfillment.tracking_number = data.tracking_number.strip()

        fulfillment.status = new_status
        db.flush()

        all_fulfillments = db.scalars(
            select(SellerFulfillment)
            .where(SellerFulfillment.order_id == order_id)
            .with_for_update()
        ).all()

        overall_status = calculate_order_status(all_fulfillments)
        order.status = overall_status

        add_tracking_event(
            db=db,
            order_id=order.id,
            status=overall_status,
            description=(
                f"Seller shipment updated to "
                f"{new_status.replace('_', ' ').title()}. "
                f"Overall order status: "
                f"{overall_status.replace('_', ' ').title()}."
            ),
        )

        db.commit()

        db.refresh(order)
        db.refresh(fulfillment)

        return get_seller_fulfillment(
            db=db,
            seller_id=seller_id,
            order_id=order_id,
        )

    except Exception:
        db.rollback()
        raise


def update_seller_cod_payment(
    db: Session,
    seller_id: int,
    order_id: int,
    payment_status: str,
):
    payment_status = payment_status.lower().strip()

    if payment_status not in {"collected", "not_received"}:
        raise ValueError("COD status must be collected or not_received.")

    try:
        order = db.scalar(
            select(Order)
            .where(Order.id == order_id)
            .with_for_update()
        )

        if order is None:
            raise ValueError("Order not found.")

        if (order.payment_type or "").lower() != "cash on delivery":
            raise ValueError(
                "Cash collection confirmation is only available for COD orders."
            )

        if (order.status or "").lower() == "cancelled":
            raise ValueError(
                "Cancelled orders cannot have cash collection confirmed."
            )

        fulfillment = db.scalar(
            select(SellerFulfillment)
            .where(
                SellerFulfillment.order_id == order_id,
                SellerFulfillment.seller_id == seller_id,
            )
            .with_for_update()
        )

        if fulfillment is None:
            raise ValueError(
                "Fulfillment record not found for this seller and order."
            )

        seller_has_items = db.scalar(
            select(OrderItem.id)
            .join(Product, Product.id == OrderItem.product_id)
            .where(
                OrderItem.order_id == order_id,
                Product.seller_id == seller_id,
            )
            .limit(1)
        )

        if seller_has_items is None:
            raise ValueError("This order does not contain your products.")

        if (fulfillment.status or "").lower() != "delivered":
            raise ValueError(
                "COD collection can only be confirmed after delivery."
            )

        fulfillment.cod_payment_status = payment_status
        db.flush()

        all_fulfillments = db.scalars(
            select(SellerFulfillment)
            .where(SellerFulfillment.order_id == order_id)
            .with_for_update()
        ).all()

        all_delivered = (
            bool(all_fulfillments)
            and all(
                (row.status or "").lower().strip() == "delivered"
                for row in all_fulfillments
            )
        )

        all_collected = (
            bool(all_fulfillments)
            and all(
                (row.cod_payment_status or "pending").lower().strip()
                == "collected"
                for row in all_fulfillments
            )
        )

        # Update the overall order status.
        if all_delivered:
            order.status = "completed"

        # Update the payment status separately.
        order.payment_status = "Paid" if all_collected else "Pending"

        add_tracking_event(
            db=db,
            order_id=order.id,
            status=order.status,
            description=(
                "Cash payment received by seller."
                if payment_status == "collected"
                else "Seller marked cash payment as not received."
            ),
        )

        db.commit()

        db.refresh(fulfillment)
        db.refresh(order)

        return get_seller_fulfillment(
            db=db,
            seller_id=seller_id,
            order_id=order_id,
        )

    except Exception:
        db.rollback()
        raise
