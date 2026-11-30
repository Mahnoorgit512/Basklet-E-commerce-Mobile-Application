
from pydantic import BaseModel, ConfigDict, EmailStr, Field


class SellerProfileUpdate(BaseModel):
    business_name: str | None = Field(default=None, min_length=2, max_length=150)
    owner_name: str | None = Field(default=None, min_length=2, max_length=150)
    phone: str | None = None
    business_email: EmailStr | None = None
    business_type: str | None = None
    business_description: str | None = None
    business_address: str | None = None
    city: str | None = None
    state: str | None = None
    postal_code: str | None = None
    tax_id: str | None = None


class SellerProfileResponse(BaseModel):
    id: int
    business_name: str
    owner_name: str
    phone: str
    business_email: str
    business_type: str
    business_description: str | None = None
    business_address: str
    city: str
    state: str | None = None
    postal_code: str | None = None
    tax_id: str | None = None
    status: str

    model_config = ConfigDict(from_attributes=True)
