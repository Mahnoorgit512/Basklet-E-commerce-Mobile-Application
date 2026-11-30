from sqlalchemy import select
from sqlalchemy.orm import Session
from app.customer.models.cart import CartItem
from app.customer.models.product import Product


def get_cart(db: Session, user_id: int):
    return db.execute(
        select(CartItem, Product)
        .join(Product, CartItem.product_id == Product.id)
        .where(
            CartItem.user_id == user_id,
            Product.is_active == True
        )
        .order_by(CartItem.created_at.desc())
    ).all()


def add_to_cart(db: Session, user_id: int, product_id: int, quantity: int):
    product = db.scalar(
        select(Product).where(
            Product.id == product_id,
            Product.is_active == True
        )
    )

    if product is None:
        raise ValueError("Product not found.")

    if product.stock_quantity < quantity:
        raise ValueError("Insufficient stock.")

    item = db.scalar(
        select(CartItem).where(
            CartItem.user_id == user_id,
            CartItem.product_id == product_id
        )
    )

    if item:
        if product.stock_quantity < item.quantity + quantity:
            raise ValueError("Insufficient stock.")
        item.quantity += quantity
    else:
        item = CartItem(
            user_id=user_id,
            product_id=product_id,
            quantity=quantity
        )
        db.add(item)

    db.commit()
    db.refresh(item)
    return item, product


def update_cart_quantity(db: Session, user_id: int, product_id: int, quantity: int):
    item = db.scalar(
        select(CartItem).where(
            CartItem.user_id == user_id,
            CartItem.product_id == product_id
        )
    )

    if item is None:
        raise ValueError("Cart item not found.")

    product = db.get(Product, product_id)

    if product is None or not product.is_active:
        raise ValueError("Product not found.")

    if quantity > product.stock_quantity:
        raise ValueError("Insufficient stock.")

    item.quantity = quantity
    db.commit()
    db.refresh(item)
    return item, product


def remove_from_cart(db: Session, user_id: int, product_id: int):
    item = db.scalar(
        select(CartItem).where(
            CartItem.user_id == user_id,
            CartItem.product_id == product_id
        )
    )

    if item is None:
        raise ValueError("Cart item not found.")

    db.delete(item)
    db.commit()