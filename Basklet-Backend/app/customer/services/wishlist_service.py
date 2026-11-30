from sqlalchemy import select
from sqlalchemy.orm import Session

from app.customer.models.wishlist import WishlistItem
from app.customer.models.product import Product
from app.customer.models.customer_activity import CustomerActivity


def get_wishlist(db: Session, user_id: int):
    return db.scalars(
        select(Product)
        .join(
            WishlistItem,
            WishlistItem.product_id == Product.id
        )
        .where(
            WishlistItem.user_id == user_id,
            Product.is_active == True
        )
        .order_by(WishlistItem.created_at.desc())
    ).all()


def add_to_wishlist(
    db: Session,
    user_id: int,
    product_id: int
):
    product = db.scalar(
        select(Product).where(
            Product.id == product_id,
            Product.is_active == True
        )
    )

    if product is None:
        raise ValueError("Product not found.")

    existing = db.scalar(
        select(WishlistItem).where(
            WishlistItem.user_id == user_id,
            WishlistItem.product_id == product_id
        )
    )

    if existing:
        return product

    item = WishlistItem(
        user_id=user_id,
        product_id=product_id
    )

    db.add(item)

    db.add(
        CustomerActivity(
            user_id=user_id,
            activity_type="wishlist_add",
            product_id=product.id,
            category_id=product.category_id,
        )
    )

    db.commit()

    return product


def remove_from_wishlist(
    db: Session,
    user_id: int,
    product_id: int
):
    item = db.scalar(
        select(WishlistItem).where(
            WishlistItem.user_id == user_id,
            WishlistItem.product_id == product_id
        )
    )

    if item is None:
        raise ValueError("Wishlist item not found.")

    db.delete(item)
    db.commit()