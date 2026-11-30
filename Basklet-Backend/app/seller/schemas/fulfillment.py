from typing import Literal

from pydantic import BaseModel, Field


class SellerFulfillmentUpdate(BaseModel):
    status: Literal[
        "accepted",
        "rejected",
        "processing",
        "shipped",
        "delivered",
    ]

    rejection_reason: str | None = None

    courier_name: str | None = Field(
        default=None,
        max_length=100,
    )

    tracking_number: str | None = Field(
        default=None,
        max_length=150,
    )


class SellerCODPaymentUpdate(BaseModel):
    status: Literal[
        "collected",
        "not_received",
    ]