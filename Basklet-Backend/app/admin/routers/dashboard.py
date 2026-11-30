
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_admin
from app.customer.models.users import User
from app.admin.schemas.dashboard import AdminDashboardResponse
from app.admin.services.dashboard_services import get_dashboard_data


router = APIRouter(
    prefix="/admin/dashboard",
    tags=["Admin Dashboard"]
)


@router.get("/", response_model=AdminDashboardResponse)
def dashboard(
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return get_dashboard_data(db)
