from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


class PaymentMethodCreate(BaseModel):
    cardholder_name: str = Field(min_length=2, max_length=100)
    card_brand: str = Field(min_length=2, max_length=30)
    last_four_digits: str = Field(pattern=r"^\d{4}$")
    expiry_month: int = Field(ge=1, le=12)
    expiry_year: int = Field(ge=2026, le=2100)
    provider_payment_method_id: str | None = Field(
        default=None,
        max_length=255
    )
    is_default: bool = False


class PaymentMethodResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    cardholder_name: str
    card_brand: str
    last_four_digits: str
    expiry_month: int
    expiry_year: int
    is_default: bool
    created_at: datetime