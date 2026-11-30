from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


class SellerApplicationCreate(BaseModel):
    business_name: str = Field(min_length=2, max_length=150)
    owner_name: str = Field(min_length=2, max_length=100)
    phone: str = Field(min_length=7, max_length=30)
    business_email: str = Field(min_length=5, max_length=255)
    business_type: str = Field(min_length=2, max_length=80)
    business_description: str = Field(min_length=10)
    business_address: str = Field(min_length=5, max_length=255)
    city: str = Field(min_length=2, max_length=100)
    state: str | None = None
    postal_code: str | None = None
    tax_id: str | None = None
    identity_document_url: str | None = None


class SellerApplicationResponse(BaseModel):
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
    reviewed_at: datetime | None
    created_at: datetime
    updated_at: datetime
