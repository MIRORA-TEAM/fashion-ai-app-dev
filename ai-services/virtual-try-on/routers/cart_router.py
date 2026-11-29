"""Cart for the logged-in user. Other users' rows are never returned."""

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, joinedload

from auth import get_current_user
from database import get_db
from models import DEFAULT_SIZES, CartItem, Product, User
from routers.products_router import product_json
from schemas import CartAddRequest, CartItemOut, CartOut, CartUpdateRequest

router = APIRouter(prefix="/cart", tags=["cart"])


def _sizes(product: Product) -> list[str]:
    return [str(size) for size in (product.sizes or DEFAULT_SIZES)]


def _load_items(db: Session, user_id: int) -> list[CartItem]:
    return (
        db.query(CartItem)
        .options(joinedload(CartItem.product).joinedload(Product.category))
        .filter(CartItem.user_id == user_id)
        .order_by(CartItem.id)
        .all()
    )


def _item_json(item: CartItem) -> dict:
    line_total = item.quantity * item.product.price
    return {
        "id": str(item.id),
        "quantity": item.quantity,
        "size": item.size,
        "line_total": line_total,
        "product": product_json(item.product),
    }


def _cart_json(items: list[CartItem]) -> dict:
    payload = [_item_json(item) for item in items]
    return {"items": payload, "total": sum(row["line_total"] for row in payload)}


def _own_item(db: Session, item_id: int, user: User) -> CartItem:
    item = (
        db.query(CartItem)
        .options(joinedload(CartItem.product).joinedload(Product.category))
        .filter(CartItem.id == item_id, CartItem.user_id == user.id)
        .first()
    )
    if item is None:
        raise HTTPException(status_code=404, detail="Cart item not found")
    return item


@router.get("", response_model=CartOut)
def get_cart(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """List the current user's cart, with product details and the cart total."""
    return _cart_json(_load_items(db, user.id))


@router.post("", response_model=CartItemOut)
def add_to_cart(
    body: CartAddRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Add a line, or increase the quantity when the same product and size exist."""
    product = (
        db.query(Product)
        .options(joinedload(Product.category))
        .filter(Product.id == body.product_id)
        .first()
    )
    if product is None:
        raise HTTPException(status_code=404, detail="Product not found")
    size = body.size.strip()
    if size not in _sizes(product):
        raise HTTPException(status_code=400, detail="Size is not available for this product")

    existing = (
        db.query(CartItem)
        .options(joinedload(CartItem.product).joinedload(Product.category))
        .filter(
            CartItem.user_id == user.id,
            CartItem.product_id == product.id,
            CartItem.size == size,
        )
        .first()
    )
    if existing is not None:
        new_quantity = existing.quantity + body.quantity
        if new_quantity > product.stock:
            raise HTTPException(status_code=400, detail=f"Not enough stock for {product.name}")
        existing.quantity = new_quantity
        db.commit()
        db.refresh(existing)
        return _item_json(existing)

    if body.quantity > product.stock:
        raise HTTPException(status_code=400, detail=f"Not enough stock for {product.name}")
    item = CartItem(user_id=user.id, product_id=product.id, quantity=body.quantity, size=size)
    db.add(item)
    try:
        db.commit()
    except IntegrityError:
        # A parallel add already created this user/product/size row.
        db.rollback()
        existing = (
            db.query(CartItem)
            .options(joinedload(CartItem.product).joinedload(Product.category))
            .filter(
                CartItem.user_id == user.id,
                CartItem.product_id == product.id,
                CartItem.size == size,
            )
            .first()
        )
        if existing is None:
            raise HTTPException(status_code=409, detail="Could not update the cart")
        new_quantity = existing.quantity + body.quantity
        if new_quantity > product.stock:
            raise HTTPException(status_code=400, detail=f"Not enough stock for {product.name}")
        existing.quantity = new_quantity
        db.commit()
        db.refresh(existing)
        return _item_json(existing)
    db.refresh(item)
    item.product = product
    return _item_json(item)


@router.put("/{item_id}", response_model=CartItemOut)
def update_cart_item(
    item_id: int,
    body: CartUpdateRequest,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Set the quantity of one of the current user's cart lines."""
    item = _own_item(db, item_id, user)
    if body.quantity > item.product.stock:
        raise HTTPException(status_code=400, detail=f"Not enough stock for {item.product.name}")
    item.quantity = body.quantity
    db.commit()
    db.refresh(item)
    return _item_json(item)


@router.delete("/{item_id}")
def delete_cart_item(
    item_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Remove one of the current user's cart lines."""
    item = _own_item(db, item_id, user)
    db.delete(item)
    db.commit()
    return {"ok": True}


@router.delete("")
def clear_cart(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """Remove every line in the current user's cart."""
    db.query(CartItem).filter(CartItem.user_id == user.id).delete(synchronize_session=False)
    db.commit()
    return {"ok": True}
