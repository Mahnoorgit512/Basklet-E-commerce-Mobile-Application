from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict, Field


class SellerProductCreate(BaseModel):
    name: str = Field(min_length=2, max_length=200)
    description: str | None = None
    category_id: int | None = None
    price: Decimal = Field(gt=0)
    stock_quantity: int = Field(default=0, ge=0)
    image_url: str | None = Field(default=None, max_length=500)


class SellerProductUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=200)
    description: str | None = None
    category_id: int | None = None
    price: Decimal | None = Field(default=None, gt=0)
    stock_quantity: int | None = Field(default=None, ge=0)
    image_url: str | None = Field(default=None, max_length=500)


class SellerProductStatusUpdate(BaseModel):
    is_active: bool


class SellerProductResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    seller_id: int | None
    category_id: int | None
    name: str
    description: str | None
    price: Decimal
    stock_quantity: int
    image_url: str | None
    is_active: bool
    created_at: datetime


class SellerProductListResponse(BaseModel):
    items: list[SellerProductResponse]
    total: int
    page: int
    page_size: int
    total_pages: int