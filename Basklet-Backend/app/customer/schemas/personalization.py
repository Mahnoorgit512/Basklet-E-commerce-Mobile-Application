
from typing import Literal

from pydantic import BaseModel, Field
from decimal import Decimal

class CustomerInterestsUpdate(BaseModel):
    category_ids: list[int] = Field(
        default_factory=list,
        max_length=50
    )


class CustomerInterestResponse(BaseModel):
    category_id: int
    category_name: str


class CustomerActivityCreate(BaseModel):
    activity_type: Literal[
        "search",
        "product_view",
        "category_view"
    ]

    product_id: int | None = Field(default=None, ge=1)
    category_id: int | None = Field(default=None, ge=1)
    search_query: str | None = Field(
        default=None,
        max_length=255
    )


class CustomerActivityResponse(BaseModel):
    id: int
    activity_type: str
    product_id: int | None
    category_id: int | None
    search_query: str | None


class RecommendedProductItem(BaseModel):
    id: int
    category_id: int | None
    category_name: str | None
    name: str
    description: str | None
    price: Decimal
    stock_quantity: int
    image_url: str | None


class CustomerRecommendationsResponse(BaseModel):
    items: list[RecommendedProductItem]
    total: int