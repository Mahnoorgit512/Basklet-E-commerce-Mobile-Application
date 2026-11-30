
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class SellerDecisionRequest(BaseModel):
    status: str = Field(
        pattern="^(approved|rejected|suspended)$"
    )
    rejection_reason: str | None = None


class AdminSellerApplicationResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    user_id: int
    business_name: str
    owner_name: str
    phone: str
    business_email: str
    business_type: str
    business_description: str
    business_address: str
    city: str
    state: str | None
    postal_code: str | None
    tax_id: str | None
    identity_document_url: str | None
    status: str
    rejection_reason: str | None
    reviewed_by: int | None
    reviewed_at: datetime | None
    created_at: datetime
    updated_at: datetime


class AdminSellerListResponse(BaseModel):
    items: list[AdminSellerApplicationResponse]
    total: int
    page: int
    page_size: int
    total_pages: int
