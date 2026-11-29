"""Read-only ORM models mirroring the MIRORA schema.

These are copies of the models in virtual-try-on/models.py so this service
can query products and categories without importing across directories.
Only the tables the chatbot needs are defined here (Product, Category).
"""

from datetime import datetime, timezone

from sqlalchemy import (
    JSON,
    DateTime,
    Float,
    ForeignKey,
    Integer,
    String,
    Text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from database import Base

DEFAULT_SIZES = ["S", "M", "L", "XL"]
DEFAULT_COLORS = [0xFF1C1208, 0xFFF0E6D3, 0xFF2A4365]


def _utcnow() -> datetime:
    return datetime.now(timezone.utc).replace(tzinfo=None)


class Category(Base):
    __tablename__ = "categories"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(80), unique=True, nullable=False)

    products: Mapped[list["Product"]] = relationship(back_populates="category")


class Product(Base):
    __tablename__ = "products"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    name: Mapped[str] = mapped_column(String(200), nullable=False, index=True)
    description: Mapped[str] = mapped_column(Text, nullable=False, default="")
    price: Mapped[float] = mapped_column(Float, nullable=False)
    image_url: Mapped[str] = mapped_column(String(500), nullable=False, default="")
    stock: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
    category_id: Mapped[int] = mapped_column(
        ForeignKey("categories.id", ondelete="RESTRICT"), nullable=False, index=True
    )
    seller_id: Mapped[int | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL"), nullable=True, index=True
    )
    gender: Mapped[str | None] = mapped_column(
        String(20), nullable=True, default="Unisex"
    )
    style: Mapped[str | None] = mapped_column(
        String(40), nullable=True, default="Casual"
    )
    fabric: Mapped[str | None] = mapped_column(
        String(40), nullable=True, default="Cotton"
    )
    sizes: Mapped[list | None] = mapped_column(
        JSON, nullable=True, default=lambda: list(DEFAULT_SIZES)
    )
    colors: Mapped[list | None] = mapped_column(
        JSON, nullable=True, default=lambda: list(DEFAULT_COLORS)
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime, default=_utcnow, nullable=False
    )

    category: Mapped["Category"] = relationship(back_populates="products")

    # ── Helper: produce a JSON dict the Flutter app can consume ──────────
    def to_dict(self) -> dict:
        return {
            "id": str(self.id),
            "name": self.name,
            "description": self.description,
            "price": self.price,
            "image_url": self.image_url,
            "stock": self.stock,
            "category": self.category.name if self.category else "",
            "gender": self.gender or "Unisex",
            "style": self.style or "Casual",
            "fabric": self.fabric or "Cotton",
            "sizes": self.sizes or DEFAULT_SIZES,
            "colors": self.colors or DEFAULT_COLORS,
        }

    def to_chroma_metadata(self) -> dict:
        """Return scalar-only metadata safe for ChromaDB storage."""
        sizes_list = self.sizes if isinstance(self.sizes, list) else DEFAULT_SIZES
        return {
            "id": str(self.id),
            "type": "product",
            "name": str(self.name or ""),
            "description": str(self.description or ""),
            "price": float(self.price or 0.0),
            "image_url": str(self.image_url or ""),
            "stock": int(self.stock or 0),
            "category": str(self.category.name if self.category else ""),
            "gender": str(self.gender or "Unisex"),
            "style": str(self.style or "Casual"),
            "fabric": str(self.fabric or "Cotton"),
            "sizes": ", ".join(str(s) for s in sizes_list),
        }

    def to_embedding_text(self) -> str:
        """Return a natural-language description used for vector embedding."""
        parts = [
            f"{self.name}.",
            f"Category: {self.category.name if self.category else 'Unknown'}.",
            f"Style: {self.style or 'Casual'}.",
            f"Gender: {self.gender or 'Unisex'}.",
            f"Fabric: {self.fabric or 'Cotton'}.",
            f"Price: Rs. {int(self.price)}.",
        ]
        if self.description:
            parts.append(self.description)
        return " ".join(parts)
