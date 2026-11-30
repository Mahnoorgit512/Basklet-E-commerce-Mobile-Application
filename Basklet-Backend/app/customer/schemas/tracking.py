from datetime import datetime
from pydantic import BaseModel, ConfigDict


class TrackingEventResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    status: str
    description: str | None
    created_at: datetime


class OrderTrackingResponse(BaseModel):
    order_id: int
    order_number: str
    current_status: str
    created_at: datetime
    updated_at: datetime
    events: list[TrackingEventResponse]