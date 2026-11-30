from sqlalchemy import select, update
from sqlalchemy.orm import Session

from app.customer.models.address import Address
from app.customer.schemas.address import AddressCreate, AddressUpdate


def get_addresses(db: Session, user_id: int):
    return db.scalars(
        select(Address)
        .where(Address.user_id == user_id)
        .order_by(Address.is_default.desc(), Address.created_at.desc())
    ).all()


def get_address(db: Session, user_id: int, address_id: int):
    return db.scalar(
        select(Address).where(
            Address.id == address_id,
            Address.user_id == user_id
        )
    )


def clear_default_address(db: Session, user_id: int):
    db.execute(
        update(Address)
        .where(
            Address.user_id == user_id,
            Address.is_default == True
        )
        .values(is_default=False)
    )


def create_address(
    db: Session,
    user_id: int,
    data: AddressCreate
):
    address_data = data.model_dump()

    existing_address = db.scalar(
        select(Address.id).where(Address.user_id == user_id).limit(1)
    )

    if address_data["is_default"] or existing_address is None:
        clear_default_address(db, user_id)
        address_data["is_default"] = True

    address = Address(
        user_id=user_id,
        **address_data
    )

    db.add(address)
    db.commit()
    db.refresh(address)

    return address


def update_address(
    db: Session,
    user_id: int,
    address_id: int,
    data: AddressUpdate
):
    address = get_address(db, user_id, address_id)

    if address is None:
        raise ValueError("Address not found.")

    address_data = data.model_dump()

    if address_data["is_default"]:
        clear_default_address(db, user_id)

    for key, value in address_data.items():
        setattr(address, key, value)

    db.commit()
    db.refresh(address)

    return address


def set_default_address(
    db: Session,
    user_id: int,
    address_id: int
):
    address = get_address(db, user_id, address_id)

    if address is None:
        raise ValueError("Address not found.")

    clear_default_address(db, user_id)
    address.is_default = True

    db.commit()
    db.refresh(address)

    return address


def delete_address(
    db: Session,
    user_id: int,
    address_id: int
):
    address = get_address(db, user_id, address_id)

    if address is None:
        raise ValueError("Address not found.")

    was_default = address.is_default

    db.delete(address)
    db.flush()

    if was_default:
        replacement = db.scalar(
            select(Address)
            .where(Address.user_id == user_id)
            .order_by(Address.created_at.desc())
            .limit(1)
        )

        if replacement:
            replacement.is_default = True

    db.commit()