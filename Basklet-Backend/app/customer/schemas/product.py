from decimal import Decimal
from pydantic import BaseModel, ConfigDict, Field
from pydantic import BaseModel


class ProductCreate(BaseModel):
    category_id: int | None = None
    name: str = Field(min_length=2, max_length=200)
    description: str | None = None
    price: Decimal = Field(gt=0, max_digits=10, decimal_places=2)
    stock_quantity: int = Field(default=0, ge=0)
    image_url: str | None = None


class ProductResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    category_id: int | None
    name: str
    description: str | None
    price: Decimal
    stock_quantity: int
    image_url: str | None
    is_active: bool
    
class ProductRatingSummary(BaseModel):
    average_rating: float
    review_count: int
    rating_1: int
    rating_2: int
    rating_3: int
    rating_4: int
    rating_5: int    
    
class ProductRatingSummary(BaseModel):
    product_id: int
    average_rating: float
    review_count: int
    rating_1: int
    rating_2: int
    rating_3: int
    rating_4: int
    rating_5: int


class ProductRatingSummariesResponse(BaseModel):
    summaries: list[ProductRatingSummary]    