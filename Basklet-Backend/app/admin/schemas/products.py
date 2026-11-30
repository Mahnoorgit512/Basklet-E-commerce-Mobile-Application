from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel


class AdminProductListItem(BaseModel):
    id: int
    name: str
    price: Decimal
    stock_quantity: int
    category_id: int | None
    image_url: str | None
    is_active: bool
    created_at: datetime


class AdminProductListResponse(BaseModel):
    items: list[AdminProductListItem]
    total: int
    page: int
    page_size: int
    total_pages: int


class AdminProductDetailResponse(BaseModel):
    id: int
    name: str
    description: str | None
    price: Decimal
    stock_quantity: int
    category_id: int | None
    image_url: str | None
    is_active: bool
    created_at: datetime


class AdminProductStatusUpdate(BaseModel):
    is_active: bool