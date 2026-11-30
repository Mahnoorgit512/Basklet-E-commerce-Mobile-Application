from datetime import datetime, timedelta, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.customer.models.category import Category
from app.customer.models.product import Product
from app.customer.models.customer_interest import CustomerInterest
from app.customer.models.customer_activity import CustomerActivity


ACTIVITY_WEIGHTS = {
    "category_view": 2,
    "search": 3,
    "product_view": 1,
    "wishlist_add": 5,
    "cart_add": 6,
    "purchase": 8,
}


def get_personalized_recommendations(
    db: Session,
    user_id: int,
    limit: int = 20
):
    # Get the customer's selected interests.
    interest_ids = set(
        db.scalars(
            select(CustomerInterest.category_id).where(
                CustomerInterest.user_id == user_id
            )
        ).all()
    )

    # Consider recent activity from the last 90 days.
    cutoff = datetime.now(timezone.utc) - timedelta(days=90)

    activities = db.scalars(
        select(CustomerActivity)
        .where(
            CustomerActivity.user_id == user_id,
            CustomerActivity.created_at >= cutoff
        )
        .order_by(CustomerActivity.created_at.desc())
        .limit(300)
    ).all()

    category_scores = {}
    interacted_product_ids = set()
    purchased_product_ids = set()
    search_queries = []

    for activity in activities:
        weight = ACTIVITY_WEIGHTS.get(activity.activity_type, 0)

        if activity.category_id:
            category_scores[activity.category_id] = (
                category_scores.get(activity.category_id, 0) + weight
            )

        if activity.product_id:
            interacted_product_ids.add(activity.product_id)

            if activity.activity_type == "purchase":
                purchased_product_ids.add(activity.product_id)

        if activity.activity_type == "search" and activity.search_query:
            search_queries.append(activity.search_query.strip().lower())

    # Selected interests receive a strong initial score.
    for category_id in interest_ids:
        category_scores[category_id] = (
            category_scores.get(category_id, 0) + 5
        )

    # Load active products that are currently available.
    rows = db.execute(
        select(Product, Category.name)
        .outerjoin(Category, Category.id == Product.category_id)
        .where(
            Product.is_active.is_(True),
            Product.stock_quantity > 0
        )
        .order_by(Product.created_at.desc())
        .limit(500)
    ).all()

    scored_products = []

    for product, category_name in rows:
        # Do not recommend products the customer has already
        # viewed, added to cart/wishlist, or purchased recently.
        if product.id in interacted_product_ids:
            continue

        score = 0

        if product.category_id:
            score += category_scores.get(product.category_id, 0)

        searchable_text = (
            f"{product.name or ''} {product.description or ''}"
        ).lower()

        # Give extra weight to products matching previous searches.
        for query in search_queries:
            words = [
                word for word in query.split()
                if len(word) > 1
            ]

            if words and any(word in searchable_text for word in words):
                score += 3

        scored_products.append({
            "score": score,
            "created_at": product.created_at,
            "item": {
                "id": product.id,
                "category_id": product.category_id,
                "category_name": category_name,
                "name": product.name,
                "description": product.description,
                "price": product.price,
                "stock_quantity": product.stock_quantity,
                "image_url": product.image_url,
            }
        })

    # Higher personalization scores appear first.
    # Newer products break ties.
    scored_products.sort(
        key=lambda item: (
            item["score"],
            item["created_at"]
        ),
        reverse=True
    )

    # If the customer has no useful history, this naturally
    # returns the newest available products first.
    recommendations = [
        item["item"]
        for item in scored_products[:limit]
    ]

    return {
        "items": recommendations,
        "total": len(recommendations)
    }