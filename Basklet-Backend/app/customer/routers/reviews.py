from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from app.core.dependencies import get_db, get_current_user
from app.customer.models.users import User
from app.customer.schemas.review import (
    ReviewCreate,
    ReviewUpdate,
    ReviewResponse
)
from app.customer.services.review_services import (
    get_product_reviews,
    create_review,
    update_review,
    delete_review
)

from app.customer.schemas.product import (
    ProductRatingSummary,
    ProductRatingSummariesResponse
)

from app.customer.services.review_services import (
    get_product_rating_summary,
    get_all_product_rating_summaries
)

router = APIRouter(prefix="/reviews", tags=["Reviews"])


@router.get(
    "/summaries",
    response_model=ProductRatingSummariesResponse
)
def list_product_rating_summaries(
    db: Session = Depends(get_db)
):
    return get_all_product_rating_summaries(db)


@router.get(
    "/product/{product_id}/summary",
    response_model=ProductRatingSummary
)
def product_rating_summary(
    product_id: int,
    db: Session = Depends(get_db)
):
    return get_product_rating_summary(db, product_id)

@router.get(
    "/product/{product_id}",
    response_model=list[ReviewResponse]
)
def list_product_reviews(
    product_id: int,
    db: Session = Depends(get_db)
):
    try:
        return get_product_reviews(db, product_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.post(
    "/{product_id}",
    response_model=ReviewResponse,
    status_code=status.HTTP_201_CREATED
)
def add_review(
    product_id: int,
    data: ReviewCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return create_review(
            db,
            current_user.id,
            product_id,
            data
        )
    except ValueError as error:
        message = str(error)
        code = 404 if message == "Product not found." else 409
        raise HTTPException(status_code=code, detail=message)


@router.put(
    "/{product_id}",
    response_model=ReviewResponse
)
def edit_review(
    product_id: int,
    data: ReviewUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        return update_review(
            db,
            current_user.id,
            product_id,
            data
        )
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))


@router.delete(
    "/{product_id}",
    status_code=status.HTTP_204_NO_CONTENT
)
def remove_review(
    product_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    try:
        delete_review(db, current_user.id, product_id)
    except ValueError as error:
        raise HTTPException(status_code=404, detail=str(error))