"""Request and response models. Password hashes are never included."""

from datetime import datetime

from typing import Literal

from pydantic import BaseModel, EmailStr, Field, field_validator


class RegisterRequest(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)


class LoginRequest(BaseModel):
    email: EmailStr
    password: str


class UserOut(BaseModel):
    id: str
    name: str
    email: str
    role: str
    created_at: datetime


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut


class CategoryOut(BaseModel):
    id: int
    name: str


class ProductCreate(BaseModel):
    name: str = Field(min_length=1, max_length=200)
    price: float
    category_id: int
    description: str = ""
    image_url: str = ""
    stock: int = 0
    gender: str | None = None
    style: str | None = None
    fabric: str | None = None
    sizes: list[str] | None = None
    colors: list[int] | None = None


class ProductUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=200)
    price: float | None = None
    category_id: int | None = None
    description: str | None = None
    image_url: str | None = None
    stock: int | None = None
    gender: str | None = None
    style: str | None = None
    fabric: str | None = None
    sizes: list[str] | None = None
    colors: list[int] | None = None


class CartAddRequest(BaseModel):
    product_id: int
    quantity: int = Field(ge=1)
    size: str = Field(min_length=1, max_length=10)

    @field_validator("product_id", mode="before")
    @classmethod
    def parse_product_id(cls, value):
        """GET /products returns ids as strings. Accept those here too."""
        if isinstance(value, str) and value.strip().isdigit():
            return int(value.strip())
        return value


class CartUpdateRequest(BaseModel):
    quantity: int = Field(ge=1)


class CartItemOut(BaseModel):
    id: str
    quantity: int
    size: str
    line_total: float
    product: dict


class CartOut(BaseModel):
    items: list[CartItemOut]
    total: float


class OrderCreate(BaseModel):
    address: str = Field(min_length=1, max_length=500)
    payment_method: Literal["cod", "card"] = "cod"

    @field_validator("payment_method", mode="before")
    @classmethod
    def parse_payment_method(cls, value):
        if isinstance(value, str):
            val = value.strip().lower()
            if val in ("cod", "card"):
                return val
        return value


class OrderStatusUpdate(BaseModel):
    status: Literal["placed", "packed", "shipped", "delivered", "cancelled"]


class OrderPaymentUpdate(BaseModel):
    payment_status: Literal["pending", "paid"]


class OrderItemOut(BaseModel):
    id: str
    product_id: str
    quantity: int
    size: str
    unit_price: float
    line_total: float
    product: dict


class OrderOut(BaseModel):
    id: str
    user_id: str
    total: float
    status: str
    address: str
    created_at: datetime
    items: list[OrderItemOut]
    payment_method: str = "cod"
    payment_status: str = "pending"
    paid_at: datetime | None = None


class SellerOrderOut(BaseModel):
    id: str
    user_id: str
    customer_name: str
    customer_email: str
    total: float
    seller_subtotal: float
    status: str
    address: str
    created_at: datetime
    payment_method: str = "cod"
    payment_status: str = "pending"
    paid_at: datetime | None = None
    items: list[OrderItemOut]


class LowStockProductOut(BaseModel):
    id: str
    name: str
    stock: int


class TopProductOut(BaseModel):
    id: str
    name: str
    units: int


class SellerSummaryOut(BaseModel):
    total_revenue: float
    units_sold: int
    orders_count: int
    pending_orders: int
    low_stock_products: list[LowStockProductOut]
    top_products: list[TopProductOut]


class SavedTryOnOut(BaseModel):
    id: str
    user_id: str
    product_id: str | None = None
    garment_name: str = ""
    image_url: str
    created_at: datetime
    product: dict | None = None

