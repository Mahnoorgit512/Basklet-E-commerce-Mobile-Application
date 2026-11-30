
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field


class CheckoutCreate(BaseModel):
    address_id: int

    # Only these cart products will be purchased.
    selected_product_ids: list[int] = Field(min_length=1)

    payment_type: str = Field(
        default="Cash on Delivery",
        pattern=r"^(Cash on Delivery|Card)$"
    )

    payment_method_id: int | None = None


class OrderItemResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    product_id: int | None
    product_name: str
    image_url: str | None
    price: Decimal
    quantity: int
    subtotal: Decimal


class OrderResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    order_number: str
    user_id: int
    address_id: int | None
    payment_method_id: int | None
    payment_type: str
    payment_status: str
    cash_collection_status: str | None = None
    status: str
    full_name: str
    phone: str
    address_line: str
    city: str
    state: str | None
    postal_code: str | None
    subtotal: Decimal
    delivery_fee: Decimal
    total: Decimal
    cancellation_reason: str | None
    created_at: datetime
    updated_at: datetime
    items: list[OrderItemResponse]


class OrderCancelRequest(BaseModel):
    reason: str | None = Field(default=None, max_length=500)
