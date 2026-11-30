from datetime import datetime
from decimal import Decimal
from pydantic import BaseModel, ConfigDict


class CustomerListItem(BaseModel):
    id: int
    email: str
    is_active: bool
    is_verified: bool
    created_at: datetime
    total_orders: int
    total_spent: Decimal

    model_config = ConfigDict(from_attributes=True)


class CustomerListResponse(BaseModel):
    items: list[CustomerListItem]
    total: int
    page: int
    page_size: int
    total_pages: int


class CustomerStatusUpdate(BaseModel):
    is_active: bool


class CustomerOrderItem(BaseModel):
    id: int
    order_number: str
    full_name: str
    phone: str
    city: str
    total: Decimal
    status: str
    payment_status: str
    payment_type: str
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class CustomerDetailResponse(BaseModel):
    id: int
    email: str
    is_active: bool
    is_verified: bool
    created_at: datetime
    total_orders: int
    total_spent: Decimal
    orders: list[CustomerOrderItem]