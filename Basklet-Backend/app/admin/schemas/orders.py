
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict


class AdminOrderItemResponse(BaseModel):
    id: int
    product_id: int | None
    product_name: str
    image_url: str | None
    price: Decimal
    quantity: int
    subtotal: Decimal

    model_config = ConfigDict(from_attributes=True)


class AdminOrderHistoryResponse(BaseModel):
    id: int
    status: str
    description: str | None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class AdminOrderListItem(BaseModel):
    id: int
    order_number: str
    customer_name: str
    phone: str
    total: Decimal
    status: str
    payment_type: str
    payment_status: str
    created_at: datetime


class AdminOrderListResponse(BaseModel):
    items: list[AdminOrderListItem]
    total: int
    page: int
    page_size: int
    total_pages: int


class AdminOrderDetailResponse(BaseModel):
    id: int
    order_number: str
    user_id: int
    full_name: str
    phone: str
    address_line: str
    city: str
    state: str | None
    postal_code: str | None
    subtotal: Decimal
    delivery_fee: Decimal
    total: Decimal
    payment_type: str
    payment_status: str
    status: str
    cancellation_reason: str | None
    created_at: datetime
    updated_at: datetime
    items: list[AdminOrderItemResponse]
    history: list[AdminOrderHistoryResponse]
    payment_method_id: int | None


class AdminOrderStatusUpdate(BaseModel):
    status: str
