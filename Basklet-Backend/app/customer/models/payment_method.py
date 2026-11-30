from datetime import datetime
from sqlalchemy import (
    String,
    Boolean,
    Integer,
    DateTime,
    ForeignKey,
    UniqueConstraint,
    func
)
from sqlalchemy.orm import Mapped, mapped_column
from app.core.database import Base


class PaymentMethod(Base):
    __tablename__ = "payment_methods"

    __table_args__ = (
        UniqueConstraint(
            "user_id",
            "provider_payment_method_id",
            name="uq_user_provider_payment_method"
        ),
    )

    id: Mapped[int] = mapped_column(primary_key=True, index=True)

    user_id: Mapped[int] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True
    )

    cardholder_name: Mapped[str] = mapped_column(
        String(100),
        nullable=False
    )

    card_brand: Mapped[str] = mapped_column(
        String(30),
        nullable=False
    )

    last_four_digits: Mapped[str] = mapped_column(
        String(4),
        nullable=False
    )

    expiry_month: Mapped[int] = mapped_column(Integer, nullable=False)
    expiry_year: Mapped[int] = mapped_column(Integer, nullable=False)

    provider_payment_method_id: Mapped[str | None] = mapped_column(
        String(255),
        nullable=True
    )

    is_default: Mapped[bool] = mapped_column(
        Boolean,
        default=False,
        nullable=False
    )

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )