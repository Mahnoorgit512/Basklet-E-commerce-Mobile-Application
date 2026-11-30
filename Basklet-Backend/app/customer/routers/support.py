from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.support import (
    SupportTicketCreate,
    SupportMessageCreate,
    SupportTicketResponse,
    SupportTicketListItem
)
from app.customer.services.support_service import (
    create_ticket,
    get_user_tickets,
    get_ticket,
    send_ticket_message,
    close_ticket
)

router = APIRouter(
    prefix="/support",
    tags=["Help & Support"]
)


@router.post(
    "/tickets",
    response_model=SupportTicketResponse,
    status_code=status.HTTP_201_CREATED
)
def submit_support_ticket(
    data: SupportTicketCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return create_ticket(
        db,
        current_user.id,
        data.subject,
        data.category,
        data.message
    )


@router.get(
    "/tickets",
    response_model=list[SupportTicketListItem]
)
def list_support_tickets(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_user_tickets(db, current_user.id)


@router.get(
    "/tickets/{ticket_id}",
    response_model=SupportTicketResponse
)
def view_support_ticket(
    ticket_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    ticket = get_ticket(db, current_user.id, ticket_id)

    if ticket is None:
        raise HTTPException(
            status_code=404,
            detail="Support request not found."
        )

    return ticket


@router.post(
    "/tickets/{ticket_id}/messages",
    response_model=SupportTicketResponse
)
def add_support_message(
    ticket_id: int,
    data: SupportMessageCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return send_ticket_message(
            db,
            current_user.id,
            ticket_id,
            data.message
        )
    except ValueError as error:
        raise HTTPException(status_code=400, detail=str(error))


@router.patch(
    "/tickets/{ticket_id}/close",
    response_model=SupportTicketResponse
)
def close_support_ticket(
    ticket_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return close_ticket(db, current_user.id, ticket_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))