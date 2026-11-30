from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.notification import (
    NotificationResponse,
    NotificationListResponse
)
from app.customer.services.notification_service import (
    get_notifications,
    mark_notification_read,
    mark_all_notifications_read,
    delete_notification,
    delete_all_notifications
)

router = APIRouter(
    prefix="/notifications",
    tags=["Notifications"]
)


@router.get("/", response_model=NotificationListResponse)
def list_notifications(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_notifications(db, current_user.id)


@router.patch("/{notification_id}/read", response_model=NotificationResponse)
def read_notification(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return mark_notification_read(
            db,
            current_user.id,
            notification_id
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.patch("/read-all", status_code=status.HTTP_204_NO_CONTENT)
def read_all_notifications(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    mark_all_notifications_read(db, current_user.id)


@router.delete("/all", status_code=status.HTTP_204_NO_CONTENT)
def remove_all_notifications(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    delete_all_notifications(db, current_user.id)


@router.delete("/{notification_id}", status_code=status.HTTP_204_NO_CONTENT)
def remove_notification(
    notification_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        delete_notification(
            db,
            current_user.id,
            notification_id
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))