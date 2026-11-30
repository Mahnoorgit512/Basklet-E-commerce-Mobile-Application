
from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class BannerCreate(BaseModel):
    title: str = Field(min_length=2, max_length=150)
    image_url: str = Field(min_length=5, max_length=1000)
    is_active: bool = True
    display_order: int = Field(default=0, ge=0)


class BannerUpdate(BaseModel):
    title: str | None = Field(default=None, min_length=2, max_length=150)
    image_url: str | None = Field(default=None, min_length=5, max_length=1000)
    is_active: bool | None = None
    display_order: int | None = Field(default=None, ge=0)


class BannerResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    image_url: str
    is_active: bool
    display_order: int
    created_at: datetime
