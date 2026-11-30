
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel


class SellerOrderItemResponse(BaseModel):
    product_id: int | None
    product_name: str
    image_url: str | None
    price: Decimal
    quantity: int
    subtotal: Decimal


class SellerOrderResponse(BaseModel):
    order_id: int
    status: str
    order_status: str
    payment_status: str | None
    created_at: datetime | None
    seller_subtotal: Decimal
    items: list[SellerOrderItemResponse]


class SellerOrderListResponse(BaseModel):
    items: list[SellerOrderResponse]
    total: int
    page: int
    page_size: int
    total_pages: int
