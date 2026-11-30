from sqlalchemy import select
from sqlalchemy.orm import Session
from app.customer.models.order import Order
from app.customer.models.order_status_history import OrderStatusHistory


def get_order_tracking(
    db: Session,
    user_id: int,
    order_id: int
):
    order = db.scalar(
        select(Order).where(
            Order.id == order_id,
            Order.user_id == user_id
        )
    )

    if order is None:
        raise ValueError("Order not found.")

    events = db.scalars(
        select(OrderStatusHistory)
        .where(OrderStatusHistory.order_id == order.id)
        .order_by(OrderStatusHistory.created_at.asc())
    ).all()

    return {
        "order_id": order.id,
        "order_number": order.order_number,
        "current_status": order.status,
        "created_at": order.created_at,
        "updated_at": order.updated_at,
        "events": events
    }


def add_tracking_event(
    db: Session,
    order_id: int,
    status: str,
    description: str | None = None
):
    event = OrderStatusHistory(
        order_id=order_id,
        status=status,
        description=description
    )

    db.add(event)
    return event