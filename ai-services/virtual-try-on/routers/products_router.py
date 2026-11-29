"""Public product reads, plus seller-only create, update, and delete."""

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import func, or_
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload

from auth import get_current_seller
from database import get_db
from models import DEFAULT_COLORS, DEFAULT_SIZES, Category, Product, User
from schemas import CategoryOut, ProductCreate, ProductUpdate

router = APIRouter(tags=["products"])


def product_json(product: Product) -> dict:
    """JSON shape consumed by Flutter Product.fromJson with no field renaming.

    id is a string. colors is a list of ARGB integers. sizes is a list of
    size labels such as "S" and "M". category is the category name.
    """
    sizes = product.sizes if product.sizes else list(DEFAULT_SIZES)
    colors = product.colors if product.colors else list(DEFAULT_COLORS)
    return {
        "id": str(product.id),
        "name": product.name,
        "price": product.price,
        "category": product.category.name if product.category else "",
        "gender": product.gender or "Unisex",
        "image_url": product.image_url,
        "description": product.description or "",
        "sizes": [str(size) for size in sizes],
        "colors": [int(color) for color in colors],
        "style": product.style or "Casual",
        "fabric": product.fabric or "Cotton",
        "is_favorite": False,
        "is_new_arrival": False,
        "is_best_seller": False,
        "stock": product.stock,
        "category_id": product.category_id,
        "seller_id": product.seller_id,
        "created_at": product.created_at.isoformat() if product.created_at else None,
    }


@router.get("/products")
def list_products(
    category_id: int | None = None,
    search: str | None = None,
    min_price: float | None = None,
    max_price: float | None = None,
    gender: str | None = None,
    style: str | None = None,
    fabric: str | None = None,
    db: Session = Depends(get_db),
):
    """List products. All query parameters are optional filters."""
    query = db.query(Product).options(joinedload(Product.category))
    if category_id is not None:
        query = query.filter(Product.category_id == category_id)
    if gender:
        query = query.filter(func.lower(Product.gender) == gender.strip().lower())
    if style:
        query = query.filter(func.lower(Product.style) == style.strip().lower())
    if fabric:
        query = query.filter(func.lower(Product.fabric) == fabric.strip().lower())
    if min_price is not None:
        query = query.filter(Product.price >= min_price)
    if max_price is not None:
        query = query.filter(Product.price <= max_price)
    if search and search.strip():
        term = f"%{search.strip().lower()}%"
        query = query.filter(
            or_(
                func.lower(Product.name).like(term),
                func.lower(Product.description).like(term),
            )
        )
    products = query.order_by(Product.id).all()
    return [product_json(product) for product in products]


@router.get("/products/{product_id}")
def get_product(product_id: int, db: Session = Depends(get_db)):
    """Return one product, or 404 when the id does not exist."""
    product = (
        db.query(Product)
        .options(joinedload(Product.category))
        .filter(Product.id == product_id)
        .first()
    )
    if product is None:
        raise HTTPException(status_code=404, detail="Product not found")
    return product_json(product)


def _require_category(db: Session, category_id: int) -> Category:
    category = db.get(Category, category_id)
    if category is None:
        raise HTTPException(status_code=400, detail="Unknown category_id")
    return category


def _own_product(db: Session, product_id: int, seller: User) -> Product:
    """404 when the product is missing, 403 when another seller owns it."""
    product = (
        db.query(Product)
        .options(joinedload(Product.category))
        .filter(Product.id == product_id)
        .first()
    )
    if product is None:
        raise HTTPException(status_code=404, detail="Product not found")
    if product.seller_id != seller.id:
        raise HTTPException(status_code=403, detail="You can only change your own products")
    return product


@router.get("/categories", response_model=list[CategoryOut])
def list_categories(db: Session = Depends(get_db)):
    """List every category."""
    categories = db.query(Category).order_by(Category.id).all()
    return [CategoryOut(id=category.id, name=category.name) for category in categories]


@router.post("/products", status_code=201)
def create_product(
    body: ProductCreate,
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Create a product owned by the logged-in seller."""
    _require_category(db, body.category_id)
    product = Product(
        name=body.name.strip(),
        description=body.description,
        price=body.price,
        image_url=body.image_url,
        stock=body.stock,
        category_id=body.category_id,
        seller_id=seller.id,
        gender=body.gender,
        style=body.style,
        fabric=body.fabric,
        sizes=body.sizes,
        colors=body.colors,
    )
    db.add(product)
    db.commit()
    db.refresh(product)
    product = (
        db.query(Product)
        .options(joinedload(Product.category))
        .filter(Product.id == product.id)
        .first()
    )
    return product_json(product)


@router.put("/products/{product_id}")
def update_product(
    product_id: int,
    body: ProductUpdate,
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Update the logged-in seller's product. Other sellers receive 403."""
    product = _own_product(db, product_id, seller)
    changes = body.model_dump(exclude_unset=True)
    if "category_id" in changes:
        _require_category(db, changes["category_id"])
    if "name" in changes and isinstance(changes["name"], str):
        changes["name"] = changes["name"].strip()
    for field, value in changes.items():
        setattr(product, field, value)
    db.commit()
    updated_id = product.id
    product = (
        db.query(Product)
        .options(joinedload(Product.category))
        .filter(Product.id == updated_id)
        .first()
    )
    return product_json(product)


@router.delete("/products/{product_id}")
def delete_product(
    product_id: int,
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Delete the logged-in seller's product. Ordered products return 409."""
    product = _own_product(db, product_id, seller)
    try:
        db.delete(product)
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=409,
            detail="This product is part of an order and cannot be deleted",
        )
    return {"ok": True}
