
from datetime import datetime
from decimal import Decimal
from pydantic import BaseModel, ConfigDict


class DashboardStats(BaseModel):
    total_customers: int
    total_sellers: int
    total_products: int
    active_products: int
    total_categories: int
    total_orders: int
    pending_orders: int
    paid_order_total: Decimal


class RecentOrder(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    order_number: str
    full_name: str
    total: Decimal
    status: str
    payment_status: str
    created_at: datetime
    customer_email: str


class AdminDashboardResponse(BaseModel):
    stats: DashboardStats
    recent_orders: list[RecentOrder]
