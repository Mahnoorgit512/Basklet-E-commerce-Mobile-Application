from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


class SupportTicketCreate(BaseModel):
    subject: str = Field(min_length=3, max_length=200)
    category: str = Field(min_length=2, max_length=100)
    message: str = Field(min_length=5, max_length=5000)


class SupportMessageCreate(BaseModel):
    message: str = Field(min_length=1, max_length=5000)


class SupportMessageResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    sender_id: int
    sender_role: str
    message: str
    created_at: datetime


class SupportTicketResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    subject: str
    category: str
    status: str
    created_at: datetime
    updated_at: datetime
    messages: list[SupportMessageResponse]


class SupportTicketListItem(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    subject: str
    category: str
    status: str
    created_at: datetime
    updated_at: datetime