
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.core.config import settings

# Customer routers
from app.customer.routers.auth import router as auth_router
from app.customer.routers.catalog import router as catalog_router
from app.customer.routers.wishlist import router as wishlist_router
from app.customer.routers.cart import router as cart_router
from app.customer.routers.reviews import router as reviews_router
from app.customer.routers.addresses import router as addresses_router
from app.customer.routers.payment_methods import router as payment_methods_router
from app.customer.routers.orders import router as orders_router
from app.customer.routers.tracking import router as tracking_router
from app.customer.routers.notifications import router as notifications_router
from app.customer.routers.support import router as support_router
from app.customer.routers.profile import router as profile_router
from app.customer.routers.banner import router as banners_router
from app.customer.routers.personalization import router as personalization_router

# Admin routers
from app.admin.routers.auth import router as admin_auth_router
from app.admin.routers.dashboard import router as admin_dashboard_router
from app.admin.routers.customers import router as admin_customers_router
from app.admin.routers.products import router as admin_products_router
from app.admin.routers.categories import router as admin_categories_router
from app.admin.routers.orders import router as admin_orders_router
from app.admin.routers.sellers import router as admin_sellers_router
from app.admin.routers.banners import router as admin_banners_router

# Seller routers
from app.seller.routers.seller_application import router as seller_application_router
from app.seller.routers.products import router as seller_products_router
from app.seller.routers.orders import router as seller_orders_router
from app.seller.routers.dashboard import router as seller_dashboard_router

# Model imports for SQLAlchemy metadata registration
from app.customer.models.product import Product
from app.customer.models.customer_interest import CustomerInterest
from app.customer.models.customer_activity import CustomerActivity
from app.seller.models.seller_application import SellerApplication
from app.seller.models.seller_fulfillment import SellerFulfillment

from app.customer.routers.personalization import router as personalization_router

app = FastAPI(
    title=settings.APP_NAME,
    version="1.0.0"
)


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Create image upload directory
UPLOAD_DIR = Path("uploads")
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

# Serve uploaded images
app.mount(
    "/uploads",
    StaticFiles(directory=str(UPLOAD_DIR)),
    name="uploads"
)


# Customer endpoints
app.include_router(auth_router)
app.include_router(catalog_router)
app.include_router(wishlist_router)
app.include_router(cart_router)
app.include_router(reviews_router)
app.include_router(addresses_router)
app.include_router(payment_methods_router)
app.include_router(orders_router)
app.include_router(tracking_router)
app.include_router(notifications_router)
app.include_router(support_router)
app.include_router(profile_router)
app.include_router(banners_router)
app.include_router(personalization_router)


# Admin endpoints
app.include_router(admin_auth_router)
app.include_router(admin_dashboard_router)
app.include_router(admin_customers_router)
app.include_router(admin_products_router)
app.include_router(admin_categories_router)
app.include_router(admin_orders_router)
app.include_router(seller_application_router)
app.include_router(admin_sellers_router)
app.include_router(admin_banners_router)


# Seller endpoints
app.include_router(seller_products_router)
app.include_router(seller_orders_router)
app.include_router(seller_dashboard_router)

app.include_router(personalization_router)

@app.get("/")
def root():
    return {
        "message": "BASKLET Backend is running!"
    }
