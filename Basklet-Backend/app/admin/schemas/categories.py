
from datetime import datetime

from pydantic import BaseModel, Field


class AdminCategoryCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    description: str | None = Field(default=None, max_length=500)
    image_url: str | None = Field(default=None, max_length=500)


class AdminCategoryUpdate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    description: str | None = Field(default=None, max_length=500)
    image_url: str | None = Field(default=None, max_length=500)


class AdminCategoryStatusUpdate(BaseModel):
    is_active: bool


class AdminCategoryListItem(BaseModel):
    id: int
    name: str
    description: str | None
    image_url: str | None
    is_active: bool
    created_at: datetime
    product_count: int


class AdminCategoryListResponse(BaseModel):
    items: list[AdminCategoryListItem]
    total: int


class AdminCategoryDetailResponse(BaseModel):
    id: int
    name: str
    description: str | None
    image_url: str | None
    is_active: bool
    created_at: datetime
    product_count: int
