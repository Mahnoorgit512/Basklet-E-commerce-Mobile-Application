
from decimal import Decimal
from sqlalchemy import select
from sqlalchemy.orm import Session
from app.customer.models.order import Order
from app.customer.models.order_item import OrderItem
from app.customer.models.cart import CartItem
from app.customer.models.product import Product
from app.customer.models.address import Address
from app.customer.models.payment_method import PaymentMethod
from app.customer.schemas.order import CheckoutCreate
from app.customer.services.tracking_service import add_tracking_event
from app.customer.services.notification_service import create_notification

from app.seller.models.seller_fulfillment import SellerFulfillment


DELIVERY_FEE = Decimal("200.00")


def get_order_items(db: Session, order_id: int):
    return db.scalars(
        select(OrderItem)
        .where(OrderItem.order_id == order_id)
        .order_by(OrderItem.id)
    ).all()


def attach_cash_collection_status(db: Session, order: Order):
    if (order.payment_type or "").lower() != "cash on delivery":
        order.cash_collection_status = "Not applicable"
        return order

    fulfillments = db.scalars(
        select(SellerFulfillment).where(
            SellerFulfillment.order_id == order.id
        )
    ).all()

    if not fulfillments:
        order.cash_collection_status = "Awaiting seller confirmation"
        return order

    statuses = [
        (item.cod_payment_status or "pending").lower()
        for item in fulfillments
    ]

    if all(status == "collected" for status in statuses):
        order.cash_collection_status = "Cash received by seller"
    elif any(status == "not_received" for status in statuses):
        order.cash_collection_status = "Cash not received"
    else:
        order.cash_collection_status = "Awaiting seller confirmation"

    return order


def get_user_orders(db: Session, user_id: int):
    orders = db.scalars(
        select(Order)
        .where(Order.user_id == user_id)
        .order_by(Order.created_at.desc())
    ).all()

    for order in orders:
        order.items = get_order_items(db, order.id)
        attach_cash_collection_status(db, order)

    return orders


def get_user_order(db: Session, user_id: int, order_id: int):
    order = db.scalar(
        select(Order).where(
            Order.id == order_id,
            Order.user_id == user_id
        )
    )

    if order is None:
        raise ValueError("Order not found.")

    order.items = get_order_items(db, order.id)
    attach_cash_collection_status(db, order)

    return order


def create_order(
    db: Session,
    user_id: int,
    data: CheckoutCreate
):
    try:
        selected_ids = data.selected_product_ids

        if not selected_ids:
            raise ValueError(
                "Please select at least one product to checkout."
            )

        if len(selected_ids) != len(set(selected_ids)):
            raise ValueError(
                "Duplicate product selections are not allowed."
            )

        address = db.scalar(
            select(Address)
            .where(
                Address.id == data.address_id,
                Address.user_id == user_id
            )
            .with_for_update()
        )

        if address is None:
            raise ValueError("Delivery address not found.")

        payment_method = None

        if data.payment_type == "Card":
            if data.payment_method_id is None:
                raise ValueError(
                    "Please select a saved payment method."
                )

            payment_method = db.scalar(
                select(PaymentMethod).where(
                    PaymentMethod.id == data.payment_method_id,
                    PaymentMethod.user_id == user_id
                )
            )

            if payment_method is None:
                raise ValueError("Payment method not found.")

            if not payment_method.provider_payment_method_id:
                raise ValueError(
                    "This card is not connected to a payment provider."
                )

            raise ValueError(
                "Card payments are not enabled yet. "
                "Please use Cash on Delivery."
            )

        # Fetch only the selected products from this customer's cart.
        cart_rows = db.execute(
            select(CartItem, Product)
            .join(Product, CartItem.product_id == Product.id)
            .where(
                CartItem.user_id == user_id,
                CartItem.product_id.in_(selected_ids),
            )
            .with_for_update()
        ).all()

        found_ids = {
            cart_item.product_id
            for cart_item, product in cart_rows
        }

        if found_ids != set(selected_ids):
            raise ValueError(
                "One or more selected products are not in your cart. "
                "Please refresh your cart and try again."
            )

        if not cart_rows:
            raise ValueError(
                "Your selected cart products were not found."
            )

        subtotal = Decimal("0.00")
        order_items_data = []
        seller_ids = set()

        for cart_item, cart_product in cart_rows:
            product = db.scalar(
                select(Product)
                .where(
                    Product.id == cart_product.id,
                    Product.is_active == True
                )
                .with_for_update()
            )

            if product is None:
                raise ValueError(
                    f"Product {cart_product.name} is no longer available."
                )

            if product.stock_quantity < cart_item.quantity:
                raise ValueError(
                    f"Insufficient stock for {product.name}."
                )

            item_subtotal = product.price * cart_item.quantity
            subtotal += item_subtotal

            if product.seller_id is not None:
                seller_ids.add(product.seller_id)

            order_items_data.append({
                "product_id": product.id,
                "product_name": product.name,
                "image_url": product.image_url,
                "price": product.price,
                "quantity": cart_item.quantity,
                "subtotal": item_subtotal
            })

        total = subtotal + DELIVERY_FEE

        order = Order(
            user_id=user_id,
            address_id=address.id,
            payment_method_id=None,
            payment_type=data.payment_type,
            payment_status="Pending",
            status="Pending",
            full_name=address.full_name,
            phone=address.phone,
            address_line=address.address_line,
            city=address.city,
            state=address.state,
            postal_code=address.postal_code,
            subtotal=subtotal,
            delivery_fee=DELIVERY_FEE,
            total=total
        )

        db.add(order)
        db.flush()

        add_tracking_event(
            db,
            order.id,
            "Pending",
            "Your order has been placed successfully."
        )

        create_notification(
            db,
            user_id,
            "Order Placed",
            f"Your order {order.order_number} has been placed successfully.",
            "order",
            order.id
        )

        for item_data in order_items_data:
            order_item = OrderItem(
                order_id=order.id,
                **item_data
            )
            db.add(order_item)

            product = db.scalar(
                select(Product)
                .where(Product.id == item_data["product_id"])
                .with_for_update()
            )

            if product is not None:
                product.stock_quantity -= item_data["quantity"]

        for seller_id in seller_ids:
            fulfillment = SellerFulfillment(
                order_id=order.id,
                seller_id=seller_id,
                status="pending"
            )
            db.add(fulfillment)

        # Delete only selected products.
        # All unselected products remain in the customer's cart.
        for cart_item, product in cart_rows:
            db.delete(cart_item)

        db.commit()
        db.refresh(order)

        order.items = get_order_items(db, order.id)
        attach_cash_collection_status(db, order)

        return order

    except Exception:
        db.rollback()
        raise


def cancel_order(
    db: Session,
    user_id: int,
    order_id: int,
    reason: str | None = None
):
    try:
        order = db.scalar(
            select(Order)
            .where(
                Order.id == order_id,
                Order.user_id == user_id
            )
            .with_for_update()
        )

        if order is None:
            raise ValueError("Order not found.")

        if order.status not in ["Pending", "Confirmed"]:
            raise ValueError(
                "This order can no longer be cancelled."
            )

        items = get_order_items(db, order.id)

        for item in items:
            if item.product_id is not None:
                product = db.scalar(
                    select(Product)
                    .where(Product.id == item.product_id)
                    .with_for_update()
                )

                if product is not None:
                    product.stock_quantity += item.quantity

        order.status = "Cancelled"
        order.cancellation_reason = reason

        fulfillments = db.scalars(
            select(SellerFulfillment)
            .where(SellerFulfillment.order_id == order.id)
            .with_for_update()
        ).all()

        for fulfillment in fulfillments:
            fulfillment.status = "cancelled"

        add_tracking_event(
            db,
            order.id,
            "Cancelled",
            reason or "Your order has been cancelled."
        )

        create_notification(
            db,
            user_id,
            "Order Cancelled",
            f"Your order {order.order_number} has been cancelled.",
            "order",
            order.id
        )

        db.commit()
        db.refresh(order)

        order.items = get_order_items(db, order.id)
        attach_cash_collection_status(db, order)

        return order

    except Exception:
        db.rollback()
        raise
