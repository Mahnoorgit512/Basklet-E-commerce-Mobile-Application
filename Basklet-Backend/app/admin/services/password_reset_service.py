
import hashlib
import secrets
import smtplib

from datetime import datetime, timedelta, timezone
from email.message import EmailMessage
from urllib.parse import urlencode

from fastapi import HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import hash_password
from app.customer.models.users import User


def send_reset_email(email: str, reset_link: str):
    if not settings.SMTP_EMAIL or not settings.SMTP_APP_PASSWORD:
        raise HTTPException(
            status_code=500,
            detail="Email service is not configured."
        )

    message = EmailMessage()
    message["Subject"] = "BASKLET Admin Password Reset"
    message["From"] = settings.SMTP_EMAIL
    message["To"] = email

    message.set_content(
        f"""
Hello,

We received a request to reset your BASKLET admin password.

Open this link to create a new password:

{reset_link}

This link expires in 15 minutes and can only be used once.

If you did not request this, ignore this email.
"""
    )

    with smtplib.SMTP(settings.SMTP_SERVER, settings.SMTP_PORT) as server:
        server.starttls()
        server.login(
            settings.SMTP_EMAIL,
            settings.SMTP_APP_PASSWORD
        )
        server.send_message(message)


def request_admin_password_reset(db: Session, email: str):
    admin = db.scalar(
        select(User).where(
            User.email == email,
            User.role == "admin",
            User.is_active.is_(True)
        )
    )

    # Return the same response whether the account exists or not.
    if not admin:
        return {
            "message": "If an active admin account exists, a reset email will be sent."
        }

    token = secrets.token_urlsafe(32)
    token_hash = hashlib.sha256(token.encode()).hexdigest()

    admin.reset_token_hash = token_hash
    admin.reset_token_expires_at = (
        datetime.now(timezone.utc) + timedelta(minutes=15)
    )

    db.commit()

    reset_link = (
        f"{settings.FRONTEND_RESET_URL}"
        f"?{urlencode({'token': token})}"
    )

    try:
        send_reset_email(admin.email, reset_link)
    except Exception:
        raise HTTPException(
            status_code=500,
            detail="Unable to send password reset email. Please try again."
        )

    return {
        "message": "If an active admin account exists, a reset email will be sent."
    }


def reset_admin_password(
    db: Session,
    token: str,
    new_password: str,
    confirm_password: str
):
    if new_password != confirm_password:
        raise HTTPException(
            status_code=400,
            detail="Passwords do not match."
        )

    token_hash = hashlib.sha256(token.encode()).hexdigest()

    admin = db.scalar(
        select(User).where(
            User.reset_token_hash == token_hash,
            User.role == "admin"
        )
    )

    if not admin or not admin.reset_token_expires_at:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired reset link."
        )

    expiry = admin.reset_token_expires_at

    if expiry.tzinfo is None:
        expiry = expiry.replace(tzinfo=timezone.utc)

    if datetime.now(timezone.utc) >= expiry:
        admin.reset_token_hash = None
        admin.reset_token_expires_at = None
        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Reset link has expired. Request a new one."
        )

    admin.password_hash = hash_password(new_password)

    # Invalidate the token after successful use.
    admin.reset_token_hash = None
    admin.reset_token_expires_at = None

    db.commit()

    return {"message": "Your password has been reset successfully."}
