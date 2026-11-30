from sqlalchemy import select, update
from sqlalchemy.orm import Session
from app.customer.models.payment_method import PaymentMethod
from app.customer.schemas.payment_method import PaymentMethodCreate


def get_payment_methods(db: Session, user_id: int):
    return db.scalars(
        select(PaymentMethod)
        .where(PaymentMethod.user_id == user_id)
        .order_by(
            PaymentMethod.is_default.desc(),
            PaymentMethod.created_at.desc()
        )
    ).all()


def get_payment_method(
    db: Session,
    user_id: int,
    payment_method_id: int
):
    return db.scalar(
        select(PaymentMethod).where(
            PaymentMethod.id == payment_method_id,
            PaymentMethod.user_id == user_id
        )
    )


def clear_default_payment_method(db: Session, user_id: int):
    db.execute(
        update(PaymentMethod)
        .where(
            PaymentMethod.user_id == user_id,
            PaymentMethod.is_default == True
        )
        .values(is_default=False)
    )


def create_payment_method(
    db: Session,
    user_id: int,
    data: PaymentMethodCreate
):
    payment_data = data.model_dump()

    existing = db.scalar(
        select(PaymentMethod.id)
        .where(PaymentMethod.user_id == user_id)
        .limit(1)
    )

    if payment_data["is_default"] or existing is None:
        clear_default_payment_method(db, user_id)
        payment_data["is_default"] = True

    payment_method = PaymentMethod(
        user_id=user_id,
        **payment_data
    )

    db.add(payment_method)
    db.commit()
    db.refresh(payment_method)

    return payment_method


def set_default_payment_method(
    db: Session,
    user_id: int,
    payment_method_id: int
):
    payment_method = get_payment_method(
        db,
        user_id,
        payment_method_id
    )

    if payment_method is None:
        raise ValueError("Payment method not found.")

    clear_default_payment_method(db, user_id)
    payment_method.is_default = True

    db.commit()
    db.refresh(payment_method)

    return payment_method


def delete_payment_method(
    db: Session,
    user_id: int,
    payment_method_id: int
):
    payment_method = get_payment_method(
        db,
        user_id,
        payment_method_id
    )

    if payment_method is None:
        raise ValueError("Payment method not found.")

    was_default = payment_method.is_default

    db.delete(payment_method)
    db.flush()

    if was_default:
        replacement = db.scalar(
            select(PaymentMethod)
            .where(PaymentMethod.user_id == user_id)
            .order_by(PaymentMethod.created_at.desc())
            .limit(1)
        )

        if replacement:
            replacement.is_default = True

    db.commit()