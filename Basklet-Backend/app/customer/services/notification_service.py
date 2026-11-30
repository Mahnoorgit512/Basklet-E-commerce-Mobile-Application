from sqlalchemy import select, func, update, delete
from sqlalchemy.orm import Session
from app.customer.models.notification import Notification


def create_notification(
    db: Session,
    user_id: int,
    title: str,
    message: str,
    notification_type: str = "general",
    related_order_id: int | None = None
):
    notification = Notification(
        user_id=user_id,
        title=title,
        message=message,
        notification_type=notification_type,
        related_order_id=related_order_id
    )

    db.add(notification)
    db.flush()

    return notification


def get_notifications(db: Session, user_id: int):
    notifications = db.scalars(
        select(Notification)
        .where(Notification.user_id == user_id)
        .order_by(Notification.created_at.desc())
    ).all()

    unread_count = db.scalar(
        select(func.count(Notification.id)).where(
            Notification.user_id == user_id,
            Notification.is_read == False
        )
    ) or 0

    return {
        "notifications": notifications,
        "unread_count": unread_count
    }


def mark_notification_read(
    db: Session,
    user_id: int,
    notification_id: int
):
    notification = db.scalar(
        select(Notification).where(
            Notification.id == notification_id,
            Notification.user_id == user_id
        )
    )

    if notification is None:
        raise ValueError("Notification not found.")

    notification.is_read = True

    db.commit()
    db.refresh(notification)

    return notification


def mark_all_notifications_read(db: Session, user_id: int):
    db.execute(
        update(Notification)
        .where(
            Notification.user_id == user_id,
            Notification.is_read == False
        )
        .values(is_read=True)
    )

    db.commit()


def delete_notification(
    db: Session,
    user_id: int,
    notification_id: int
):
    notification = db.scalar(
        select(Notification).where(
            Notification.id == notification_id,
            Notification.user_id == user_id
        )
    )

    if notification is None:
        raise ValueError("Notification not found.")

    db.delete(notification)
    db.commit()


def delete_all_notifications(db: Session, user_id: int):
    db.execute(
        delete(Notification).where(
            Notification.user_id == user_id
        )
    )

    db.commit()