
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.customer.models.banner import Banner


def get_active_banners(db: Session):
    return db.scalars(
        select(Banner)
        .where(Banner.is_active == True)
        .order_by(Banner.display_order.asc(), Banner.created_at.desc())
    ).all()


def get_all_banners(db: Session):
    return db.scalars(
        select(Banner)
        .order_by(Banner.display_order.asc(), Banner.created_at.desc())
    ).all()


def get_banner(db: Session, banner_id: int):
    return db.get(Banner, banner_id)


def create_banner(db: Session, data):
    banner = Banner(**data.model_dump())

    db.add(banner)
    db.commit()
    db.refresh(banner)

    return banner


def update_banner(db: Session, banner_id: int, data):
    banner = get_banner(db, banner_id)

    if banner is None:
        raise ValueError("Banner not found.")

    updates = data.model_dump(exclude_unset=True)

    for field, value in updates.items():
        setattr(banner, field, value)

    db.commit()
    db.refresh(banner)

    return banner


def delete_banner(db: Session, banner_id: int):
    banner = get_banner(db, banner_id)

    if banner is None:
        raise ValueError("Banner not found.")

    db.delete(banner)
    db.commit()
