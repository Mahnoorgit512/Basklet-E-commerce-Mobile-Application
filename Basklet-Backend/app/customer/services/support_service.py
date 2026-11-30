from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload
from app.customer.models.support_ticket import SupportTicket, SupportMessage


def create_ticket(
    db: Session,
    user_id: int,
    subject: str,
    category: str,
    message: str
):
    ticket = SupportTicket(
        user_id=user_id,
        subject=subject,
        category=category,
        status="Open"
    )

    db.add(ticket)
    db.flush()

    first_message = SupportMessage(
        ticket_id=ticket.id,
        sender_id=user_id,
        sender_role="customer",
        message=message
    )

    db.add(first_message)
    db.commit()

    return get_ticket(db, user_id, ticket.id)


def get_user_tickets(db: Session, user_id: int):
    return db.scalars(
        select(SupportTicket)
        .where(SupportTicket.user_id == user_id)
        .order_by(SupportTicket.updated_at.desc())
    ).all()


def get_ticket(db: Session, user_id: int, ticket_id: int):
    return db.scalar(
        select(SupportTicket)
        .options(selectinload(SupportTicket.messages))
        .where(
            SupportTicket.id == ticket_id,
            SupportTicket.user_id == user_id
        )
    )


def send_ticket_message(
    db: Session,
    user_id: int,
    ticket_id: int,
    message: str
):
    ticket = get_ticket(db, user_id, ticket_id)

    if ticket is None:
        raise ValueError("Support request not found.")

    if ticket.status in ["Resolved", "Closed"]:
        raise ValueError("This support request is closed.")

    new_message = SupportMessage(
        ticket_id=ticket.id,
        sender_id=user_id,
        sender_role="customer",
        message=message
    )

    db.add(new_message)
    ticket.status = "Open"

    db.commit()

    return get_ticket(db, user_id, ticket_id)


def close_ticket(db: Session, user_id: int, ticket_id: int):
    ticket = db.scalar(
        select(SupportTicket).where(
            SupportTicket.id == ticket_id,
            SupportTicket.user_id == user_id
        )
    )

    if ticket is None:
        raise ValueError("Support request not found.")

    ticket.status = "Closed"
    db.commit()

    return get_ticket(db, user_id, ticket_id)