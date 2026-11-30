
from sqlalchemy import select, func, case
from sqlalchemy.orm import Session

from app.customer.models.review import Review
from app.customer.models.product import Product
from app.customer.models.user_profile import UserProfile
from app.customer.schemas.review import ReviewCreate, ReviewUpdate


def _review_response(db: Session, review: Review):
    full_name = db.scalar(
        select(UserProfile.full_name).where(
            UserProfile.user_id == review.user_id
        )
    )

    return {
        "id": review.id,
        "user_id": review.user_id,
        "product_id": review.product_id,
        "reviewer_name": full_name or "Customer",
        "rating": review.rating,
        "comment": review.comment,
        "created_at": review.created_at,
    }


def get_product_reviews(db: Session, product_id: int):
    product = db.scalar(
        select(Product).where(
            Product.id == product_id,
            Product.is_active.is_(True)
        )
    )

    if product is None:
        raise ValueError("Product not found.")

    reviews = db.scalars(
        select(Review)
        .where(Review.product_id == product_id)
        .order_by(Review.created_at.desc())
    ).all()

    return [
        _review_response(db, review)
        for review in reviews
    ]


def create_review(
    db: Session,
    user_id: int,
    product_id: int,
    data: ReviewCreate
):
    product = db.scalar(
        select(Product).where(
            Product.id == product_id,
            Product.is_active.is_(True)
        )
    )

    if product is None:
        raise ValueError("Product not found.")

    existing = db.scalar(
        select(Review).where(
            Review.user_id == user_id,
            Review.product_id == product_id
        )
    )

    if existing:
        raise ValueError("You have already reviewed this product.")

    review = Review(
        user_id=user_id,
        product_id=product_id,
        rating=data.rating,
        comment=data.comment
    )

    db.add(review)
    db.commit()
    db.refresh(review)

    return _review_response(db, review)


def update_review(
    db: Session,
    user_id: int,
    product_id: int,
    data: ReviewUpdate
):
    review = db.scalar(
        select(Review).where(
            Review.user_id == user_id,
            Review.product_id == product_id
        )
    )

    if review is None:
        raise ValueError("Your review was not found.")

    review.rating = data.rating
    review.comment = data.comment

    db.commit()
    db.refresh(review)

    return _review_response(db, review)


def delete_review(db: Session, user_id: int, product_id: int):
    review = db.scalar(
        select(Review).where(
            Review.user_id == user_id,
            Review.product_id == product_id
        )
    )

    if review is None:
        raise ValueError("Your review was not found.")

    db.delete(review)
    db.commit()


def get_product_rating_summary(db: Session, product_id: int):
    result = db.execute(
        select(
            func.coalesce(func.avg(Review.rating), 0),
            func.count(Review.id),
            func.sum(case((Review.rating == 1, 1), else_=0)),
            func.sum(case((Review.rating == 2, 1), else_=0)),
            func.sum(case((Review.rating == 3, 1), else_=0)),
            func.sum(case((Review.rating == 4, 1), else_=0)),
            func.sum(case((Review.rating == 5, 1), else_=0))
        ).where(Review.product_id == product_id)
    ).one()

    return {
        "product_id": product_id,
        "average_rating": round(float(result[0]), 1),
        "review_count": result[1],
        "rating_1": result[2] or 0,
        "rating_2": result[3] or 0,
        "rating_3": result[4] or 0,
        "rating_4": result[5] or 0,
        "rating_5": result[6] or 0
    }


def get_all_product_rating_summaries(db: Session):
    results = db.execute(
        select(
            Review.product_id,
            func.round(func.avg(Review.rating), 1),
            func.count(Review.id),
            func.sum(case((Review.rating == 1, 1), else_=0)),
            func.sum(case((Review.rating == 2, 1), else_=0)),
            func.sum(case((Review.rating == 3, 1), else_=0)),
            func.sum(case((Review.rating == 4, 1), else_=0)),
            func.sum(case((Review.rating == 5, 1), else_=0))
        )
        .group_by(Review.product_id)
    ).all()

    return {
        "summaries": [
            {
                "product_id": row[0],
                "average_rating": float(row[1] or 0),
                "review_count": row[2],
                "rating_1": row[3] or 0,
                "rating_2": row[4] or 0,
                "rating_3": row[5] or 0,
                "rating_4": row[6] or 0,
                "rating_5": row[7] or 0
            }
            for row in results
        ]
    }
