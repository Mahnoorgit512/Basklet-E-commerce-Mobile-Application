
from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.personalization import (
    CustomerInterestsUpdate,
    CustomerInterestResponse,
    CustomerActivityCreate,
    CustomerActivityResponse
)
from app.customer.services.personalization_service import (
    get_customer_interests,
    update_customer_interests,
    record_customer_activity
)
from fastapi import Query

from app.customer.schemas.personalization import (
    CustomerRecommendationsResponse,
)

from app.customer.services.recommendation_service import (
    get_personalized_recommendations,
)

router = APIRouter(
    prefix="/personalization",
    tags=["Personalization"]
)


@router.get(
    "/interests",
    response_model=list[CustomerInterestResponse]
)
def read_customer_interests(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_customer_interests(db, current_user.id)


@router.put(
    "/interests",
    response_model=list[CustomerInterestResponse]
)
def save_customer_interests(
    data: CustomerInterestsUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return update_customer_interests(
            db,
            current_user.id,
            data.category_ids
        )
    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )


@router.post(
    "/activity",
    response_model=CustomerActivityResponse,
    status_code=201
)
def create_customer_activity(
    data: CustomerActivityCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return record_customer_activity(
            db=db,
            user_id=current_user.id,
            activity_type=data.activity_type,
            product_id=data.product_id,
            category_id=data.category_id,
            search_query=data.search_query
        )
    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )


@router.get(
    "/recommendations",
    response_model=CustomerRecommendationsResponse
)
def read_personalized_recommendations(
    limit: int = Query(default=20, ge=1, le=50),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    return get_personalized_recommendations(
        db=db,
        user_id=current_user.id,
        limit=limit
    )