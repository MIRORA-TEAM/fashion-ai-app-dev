"""Idempotent sample data for MIRORA.

Safe to run more than once: categories, users, and products are matched by
name or email and are not inserted again. Passwords are read from
SEED_SELLER_PASSWORD and SEED_CUSTOMER_PASSWORD from the environment.
"""

import os
from pathlib import Path

import bcrypt
from dotenv import load_dotenv

from database import SessionLocal, engine
from models import Base, Category, Product, User

load_dotenv()

CATEGORIES = ["Tops", "Dresses", "Bottoms"]

# colors are ARGB integers, the same values Flutter stores in Product.colorValues
# and reads from the JSON key "colors".
PRODUCTS = [
    {
        "name": "Linen Camp Shirt",
        "description": "Breathable relaxed linen button-down. Cool enough for a Colombo afternoon.",
        "price": 4500,
        "image_url": "https://images.unsplash.com/photo-1596755094514-f87e34085b2c?w=500&q=80",
        "stock": 24,
        "category": "Tops",
        "gender": "Men",
        "style": "Casual",
        "fabric": "Linen",
        "sizes": ["S", "M", "L", "XL"],
        "colors": [0xFFF0E6D3, 0xFF1C1208],
    },
    {
        "name": "Oxford Office Shirt",
        "description": "Crisp cotton oxford with a clean collar for lectures and office days.",
        "price": 5200,
        "image_url": "https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=500&q=80",
        "stock": 18,
        "category": "Tops",
        "gender": "Men",
        "style": "Office Wear",
        "fabric": "Cotton",
        "sizes": ["S", "M", "L", "XL"],
        "colors": [0xFFFFFFFF, 0xFF2A4365],
    },
    {
        "name": "Silk Cami Top",
        "description": "Light cami with a soft drape, meant to sit under a blazer or on its own.",
        "price": 6800,
        "image_url": "https://images.unsplash.com/photo-1485968579580-b6d095142e6e?w=500&q=80",
        "stock": 12,
        "category": "Tops",
        "gender": "Women",
        "style": "Party Wear",
        "fabric": "Cotton",
        "sizes": ["XS", "S", "M", "L"],
        "colors": [0xFF1C1208, 0xFFF0E6D3],
    },
    {
        "name": "Kids Cotton Tee",
        "description": "Soft cotton tee with a ribbed neckline, cut for everyday play.",
        "price": 2200,
        "image_url": "https://images.unsplash.com/photo-1519238263530-99bdd11df2ea?w=500&q=80",
        "stock": 30,
        "category": "Tops",
        "gender": "Kids",
        "style": "Casual",
        "fabric": "Cotton",
        "sizes": ["S", "M", "L"],
        "colors": [0xFF2A4365, 0xFFFFFFFF],
    },
    {
        "name": "Floral Midi Dress",
        "description": "Tiered midi dress with a gathered waist and a small floral print.",
        "price": 7200,
        "image_url": "https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=500&q=80",
        "stock": 10,
        "category": "Dresses",
        "gender": "Women",
        "style": "Party Wear",
        "fabric": "Cotton",
        "sizes": ["XS", "S", "M", "L"],
        "colors": [0xFFF0E6D3, 0xFF2A4365],
    },
    {
        "name": "Linen Shirt Dress",
        "description": "Straight shirt dress in washed linen, with a self-belt and side pockets.",
        "price": 8900,
        "image_url": "https://images.unsplash.com/photo-1495385794356-15371f348c31?w=500&q=80",
        "stock": 8,
        "category": "Dresses",
        "gender": "Women",
        "style": "Casual",
        "fabric": "Linen",
        "sizes": ["S", "M", "L"],
        "colors": [0xFFF0E6D3, 0xFFFFFFFF],
    },
    {
        "name": "Sheath Office Dress",
        "description": "Knee-length sheath with a modest neckline for presentations and interviews.",
        "price": 9600,
        "image_url": "https://images.unsplash.com/photo-1539008835657-9e8e9680c956?w=500&q=80",
        "stock": 9,
        "category": "Dresses",
        "gender": "Women",
        "style": "Office Wear",
        "fabric": "Cotton",
        "sizes": ["S", "M", "L", "XL"],
        "colors": [0xFF1C1208, 0xFF2A4365],
    },
    {
        "name": "Kids Party Dress",
        "description": "Lightweight party dress with a full skirt and a covered button back.",
        "price": 4800,
        "image_url": "https://images.unsplash.com/photo-1518831959646-742c3a14ebf7?w=500&q=80",
        "stock": 14,
        "category": "Dresses",
        "gender": "Kids",
        "style": "Party Wear",
        "fabric": "Cotton",
        "sizes": ["S", "M", "L"],
        "colors": [0xFFF0E6D3, 0xFF1C1208],
    },
    {
        "name": "Chino Trousers",
        "description": "Slim cotton twill chinos with a flat front and a mid rise.",
        "price": 5800,
        "image_url": "https://images.unsplash.com/photo-1624378439575-d8705ad7ae80?w=500&q=80",
        "stock": 20,
        "category": "Bottoms",
        "gender": "Men",
        "style": "Casual",
        "fabric": "Cotton",
        "sizes": ["M", "L", "XL", "2XL"],
        "colors": [0xFF1C1208, 0xFFF0E6D3],
    },
    {
        "name": "Straight Denim Jeans",
        "description": "Vintage-wash straight jeans with a regular rise. Cut to be worn by anyone.",
        "price": 7500,
        "image_url": "https://images.unsplash.com/photo-1542272604-787c3835535d?w=500&q=80",
        "stock": 16,
        "category": "Bottoms",
        "gender": "Unisex",
        "style": "Casual",
        "fabric": "Denim",
        "sizes": ["S", "M", "L", "XL"],
        "colors": [0xFF2A4365, 0xFF1C1208],
    },
    {
        "name": "Wide-Leg Linen Trousers",
        "description": "High-rise wide-leg trousers in airy linen, with a concealed side zip.",
        "price": 6400,
        "image_url": "https://images.unsplash.com/photo-1594633312681-425c7b97ccd1?w=500&q=80",
        "stock": 11,
        "category": "Bottoms",
        "gender": "Women",
        "style": "Casual",
        "fabric": "Linen",
        "sizes": ["XS", "S", "M", "L"],
        "colors": [0xFFF0E6D3, 0xFFFFFFFF],
    },
    {
        "name": "Tailored Office Trousers",
        "description": "Pressed wool-touch cotton trousers with a sharp crease for formal wear.",
        "price": 8200,
        "image_url": "https://images.unsplash.com/photo-1473966968600-fa801b869a1a?w=500&q=80",
        "stock": 13,
        "category": "Bottoms",
        "gender": "Men",
        "style": "Formal",
        "fabric": "Cotton",
        "sizes": ["S", "M", "L", "XL"],
        "colors": [0xFF1C1208, 0xFF2A4365],
    },
]


def _hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def _password_for(env_name: str) -> str:
    """Read password from the environment variable, falling back to a default if not set."""
    existing = os.environ.get(env_name, "").strip()
    if existing:
        return existing
    return "Mirora1234!"


def _get_or_create_user(db, *, name: str, email: str, role: str, env_name: str) -> User:
    user = db.query(User).filter(User.email == email).first()
    if user is not None:
        return user
    user = User(
        name=name,
        email=email,
        password_hash=_hash_password(_password_for(env_name)),
        role=role,
    )
    db.add(user)
    db.flush()
    return user


def seed() -> None:
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        categories = {}
        for name in CATEGORIES:
            category = db.query(Category).filter(Category.name == name).first()
            if category is None:
                category = Category(name=name)
                db.add(category)
                db.flush()
            categories[name] = category

        seller = _get_or_create_user(
            db,
            name="Mirora Seller",
            email="seller@mirora.com",
            role="seller",
            env_name="SEED_SELLER_PASSWORD",
        )
        _get_or_create_user(
            db,
            name="Mirora Customer",
            email="customer@mirora.com",
            role="customer",
            env_name="SEED_CUSTOMER_PASSWORD",
        )

        created = 0
        for row in PRODUCTS:
            if db.query(Product).filter(Product.name == row["name"]).first():
                continue
            db.add(
                Product(
                    name=row["name"],
                    description=row["description"],
                    price=row["price"],
                    image_url=row["image_url"],
                    stock=row["stock"],
                    category_id=categories[row["category"]].id,
                    seller_id=seller.id,
                    gender=row["gender"],
                    style=row["style"],
                    fabric=row["fabric"],
                    sizes=row["sizes"],
                    colors=row["colors"],
                )
            )
            created += 1
        db.commit()
        print(f"Seed complete. New products inserted: {created}.")
    except Exception:
        db.rollback()
        raise
    finally:
        db.close()


if __name__ == "__main__":
    seed()
