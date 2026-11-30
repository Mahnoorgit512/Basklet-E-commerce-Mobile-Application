import hashlib
import secrets
import smtplib

from datetime import datetime, timedelta, timezone
from email.message import EmailMessage

from fastapi import HTTPException
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.core.config import settings
from app.core.security import hash_password
from app.customer.models.users import User


GENERIC_MESSAGE = (
    "If an active Buyer or Seller account exists for this email, "
    "a password reset code will be sent."
)


def _send_reset_otp(email: str, otp: str) -> None:
    if not settings.SMTP_EMAIL or not settings.SMTP_APP_PASSWORD:
        raise RuntimeError("SMTP email settings are not configured.")

    message = EmailMessage()
    message["Subject"] = "BASKLET Password Reset Code"
    message["From"] = settings.SMTP_EMAIL
    message["To"] = email

    message.set_content(
        f"""Hello,

We received a request to reset your BASKLET password.

Your verification code is: {otp}

This code expires in 10 minutes and can only be used once.

If you did not request this code, you can ignore this email.

BASKLET Support
"""
    )

    with smtplib.SMTP(
        settings.SMTP_SERVER,
        settings.SMTP_PORT,
        timeout=20
    ) as server:
        server.starttls()
        server.login(
            settings.SMTP_EMAIL,
            settings.SMTP_APP_PASSWORD
        )
        server.send_message(message)


def request_customer_password_reset(
    db: Session,
    email: str
) -> dict:

    normalized_email = email.strip().lower()

    user = db.scalar(
        select(User).where(
            func.lower(User.email) == normalized_email,
            User.is_active.is_(True),
            User.role != "admin"
        )
    )

    if not user:
        return {"message": GENERIC_MESSAGE}

    otp = f"{secrets.randbelow(1_000_000):06d}"

    user.reset_token_hash = hashlib.sha256(
        otp.encode()
    ).hexdigest()

    user.reset_token_expires_at = (
        datetime.now(timezone.utc) + timedelta(minutes=10)
    )

    user.reset_attempts = 0

    db.commit()

    try:
        _send_reset_otp(user.email, otp)

    except Exception:
        user.reset_token_hash = None
        user.reset_token_expires_at = None
        user.reset_attempts = 0

        db.commit()

        raise HTTPException(
            status_code=503,
            detail="We couldn't send the reset email. Check the email settings and try again."
        )

    return {"message": GENERIC_MESSAGE}


def reset_customer_password(
    db: Session,
    email: str,
    otp: str,
    new_password: str,
    confirm_password: str
) -> dict:

    if new_password != confirm_password:
        raise HTTPException(
            status_code=400,
            detail="Passwords do not match."
        )

    normalized_email = email.strip().lower()

    user = db.scalar(
        select(User).where(
            func.lower(User.email) == normalized_email,
            User.is_active.is_(True),
            User.role != "admin"
        )
    )

    if not user or not user.reset_token_hash:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code. Request a new code."
        )

    if user.reset_attempts >= 5:
        user.reset_token_hash = None
        user.reset_token_expires_at = None
        user.reset_attempts = 0

        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Too many incorrect attempts. Request a new code."
        )

    expiry = user.reset_token_expires_at

    if not expiry:
        raise HTTPException(
            status_code=400,
            detail="Invalid or expired verification code. Request a new code."
        )

    if expiry.tzinfo is None:
        expiry = expiry.replace(tzinfo=timezone.utc)

    if datetime.now(timezone.utc) >= expiry:
        user.reset_token_hash = None
        user.reset_token_expires_at = None
        user.reset_attempts = 0

        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Verification code has expired. Request a new code."
        )

    submitted_hash = hashlib.sha256(
        otp.encode()
    ).hexdigest()

    if not secrets.compare_digest(
        submitted_hash,
        user.reset_token_hash
    ):
        user.reset_attempts += 1

        if user.reset_attempts >= 5:
            user.reset_token_hash = None
            user.reset_token_expires_at = None
            user.reset_attempts = 0

        db.commit()

        raise HTTPException(
            status_code=400,
            detail="Incorrect verification code."
        )

    user.password_hash = hash_password(new_password)

    user.reset_token_hash = None
    user.reset_token_expires_at = None
    user.reset_attempts = 0

    db.commit()

    return {
        "message": "Your BASKLET password has been reset successfully."
    }