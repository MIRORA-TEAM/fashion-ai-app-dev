"""Orders for the logged-in user. Checkout updates stock and the cart together."""

from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import func
from sqlalchemy.orm import Session, joinedload

from auth import get_current_seller, get_current_user
from database import get_db
from models import CartItem, Order, OrderItem, Product, User
from routers.products_router import product_json
from schemas import (
    OrderCreate,
    OrderOut,
    OrderPaymentUpdate,
    OrderStatusUpdate,
    SellerOrderOut,
    SellerSummaryOut,
)

router = APIRouter(prefix="/orders", tags=["orders"])
seller_router = APIRouter(prefix="/seller", tags=["seller"])


def _orders(db: Session):
    return db.query(Order).options(
        joinedload(Order.items).joinedload(OrderItem.product).joinedload(Product.category)
    )


def _order_json(order: Order) -> dict:
    items = []
    sorted_items = sorted(order.items, key=lambda i: i.id) if order.items else []
    for item in sorted_items:
        line_total = round(item.quantity * item.unit_price, 2)
        items.append(
            {
                "id": str(item.id),
                "product_id": str(item.product_id),
                "quantity": item.quantity,
                "size": item.size,
                "unit_price": item.unit_price,
                "line_total": line_total,
                "product": product_json(item.product) if item.product is not None else {},
            }
        )
    return {
        "id": str(order.id),
        "user_id": str(order.user_id),
        "total": round(order.total, 2),
        "status": order.status,
        "address": order.address,
        "created_at": order.created_at,
        "items": items,
        "payment_method": order.payment_method,
        "payment_status": order.payment_status,
        "paid_at": order.paid_at,
    }


def _seller_can_see(order: Order, seller: User) -> bool:
    return any(
        item.product is not None and item.product.seller_id == seller.id for item in order.items
    )


@router.post("", response_model=OrderOut, status_code=201)
def place_order(
    body: OrderCreate,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Create an order from the cart. Stock, order lines, and the cart commit together."""
    address = body.address.strip()
    if not address:
        raise HTTPException(status_code=400, detail="Address is required")

    cart_items = (
        db.query(CartItem)
        .options(joinedload(CartItem.product))
        .filter(CartItem.user_id == user.id)
        .order_by(CartItem.id)
        .all()
    )
    if not cart_items:
        raise HTTPException(status_code=400, detail="Your cart is empty")

    needed_per_product: dict[int, int] = {}
    for item in cart_items:
        needed_per_product[item.product_id] = (
            needed_per_product.get(item.product_id, 0) + item.quantity
        )

    for item in cart_items:
        name = item.product.name if item.product is not None else "a removed product"
        if item.product is None or needed_per_product[item.product_id] > item.product.stock:
            db.rollback()
            raise HTTPException(status_code=400, detail=f"Not enough stock for {name}")

    try:
        payment_method = body.payment_method
        if payment_method == "card":
            payment_status = "paid"
            paid_at = datetime.now(timezone.utc).replace(tzinfo=None)
        else:
            payment_status = "pending"
            paid_at = None

        order = Order(
            user_id=user.id,
            address=address,
            status="placed",
            total=0.0,
            payment_method=payment_method,
            payment_status=payment_status,
            paid_at=paid_at,
        )
        db.add(order)
        db.flush()
        total = 0.0
        for item in cart_items:
            unit_price = item.product.price
            total += item.quantity * unit_price
            db.add(
                OrderItem(
                    order_id=order.id,
                    product_id=item.product_id,
                    quantity=item.quantity,
                    size=item.size,
                    unit_price=unit_price,
                )
            )
            item.product.stock -= item.quantity
            db.delete(item)
        order.total = total
        order_id = order.id
        db.commit()
    except Exception:
        db.rollback()
        raise

    saved = _orders(db).filter(Order.id == order_id).first()
    return _order_json(saved)


@router.get("", response_model=list[OrderOut])
def list_orders(user: User = Depends(get_current_user), db: Session = Depends(get_db)):
    """List the current user's orders, newest first."""
    orders = (
        _orders(db)
        .filter(Order.user_id == user.id)
        .order_by(Order.created_at.desc(), Order.id.desc())
        .all()
    )
    return [_order_json(order) for order in orders]


def _get_seller_summary(seller: User, db: Session) -> dict:
    revenue_and_units = (
        db.query(
            func.coalesce(func.sum(OrderItem.quantity * OrderItem.unit_price), 0.0),
            func.coalesce(func.sum(OrderItem.quantity), 0),
        )
        .select_from(OrderItem)
        .join(Order, OrderItem.order_id == Order.id)
        .join(Product, OrderItem.product_id == Product.id)
        .filter(Product.seller_id == seller.id)
        .filter(Order.status != "cancelled")
        .first()
    )
    total_revenue = round(float(revenue_and_units[0]), 2)
    units_sold = int(revenue_and_units[1])

    orders_count = (
        db.query(func.count(func.distinct(Order.id)))
        .select_from(Order)
        .join(OrderItem, Order.id == OrderItem.order_id)
        .join(Product, OrderItem.product_id == Product.id)
        .filter(Product.seller_id == seller.id)
        .filter(Order.status != "cancelled")
        .scalar()
    ) or 0

    pending_orders = (
        db.query(func.count(func.distinct(Order.id)))
        .select_from(Order)
        .join(OrderItem, Order.id == OrderItem.order_id)
        .join(Product, OrderItem.product_id == Product.id)
        .filter(Product.seller_id == seller.id)
        .filter(Order.status.in_(["placed", "packed"]))
        .scalar()
    ) or 0

    low_stock_rows = (
        db.query(Product.id, Product.name, Product.stock)
        .filter(Product.seller_id == seller.id)
        .filter(Product.stock <= 5)
        .order_by(Product.stock.asc(), Product.id.asc())
        .all()
    )
    low_stock_products = [
        {"id": str(p[0]), "name": p[1], "stock": p[2]}
        for p in low_stock_rows
    ]

    top_rows = (
        db.query(
            Product.id,
            Product.name,
            func.sum(OrderItem.quantity).label("units"),
        )
        .select_from(OrderItem)
        .join(Order, OrderItem.order_id == Order.id)
        .join(Product, OrderItem.product_id == Product.id)
        .filter(Product.seller_id == seller.id)
        .filter(Order.status != "cancelled")
        .group_by(Product.id, Product.name)
        .order_by(func.sum(OrderItem.quantity).desc(), Product.id.asc())
        .limit(5)
        .all()
    )
    top_products = [
        {"id": str(row[0]), "name": row[1], "units": int(row[2])}
        for row in top_rows
    ]

    return {
        "total_revenue": total_revenue,
        "units_sold": units_sold,
        "orders_count": orders_count,
        "pending_orders": pending_orders,
        "low_stock_products": low_stock_products,
        "top_products": top_products,
    }


@seller_router.get("/summary", response_model=SellerSummaryOut)
def seller_summary(
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Sales summary for the logged-in seller's products only."""
    return _get_seller_summary(seller, db)


@router.get("/seller/summary", response_model=SellerSummaryOut)
def orders_seller_summary(
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Sales summary for the logged-in seller's products only."""
    return _get_seller_summary(seller, db)


@router.get("/seller", response_model=list[SellerOrderOut])
def list_seller_orders(
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Orders containing at least one product belonging to the logged-in seller.

    Returns only the items belonging to this seller and the seller's subtotal.
    """
    orders = (
        db.query(Order)
        .filter(Order.items.any(OrderItem.product.has(Product.seller_id == seller.id)))
        .options(
            joinedload(Order.user),
            joinedload(Order.items).joinedload(OrderItem.product).joinedload(Product.category),
        )
        .order_by(Order.created_at.desc(), Order.id.desc())
        .all()
    )
    results = []
    for order in orders:
        seller_items = [
            item for item in order.items
            if item.product is not None and item.product.seller_id == seller.id
        ]
        sorted_seller_items = sorted(seller_items, key=lambda i: i.id)
        items_json = []
        for item in sorted_seller_items:
            line_total = round(item.quantity * item.unit_price, 2)
            items_json.append(
                {
                    "id": str(item.id),
                    "product_id": str(item.product_id),
                    "quantity": item.quantity,
                    "size": item.size,
                    "unit_price": item.unit_price,
                    "line_total": line_total,
                    "product": product_json(item.product) if item.product is not None else {},
                }
            )
        seller_subtotal = round(sum(item.quantity * item.unit_price for item in seller_items), 2)
        results.append(
            {
                "id": str(order.id),
                "user_id": str(order.user_id),
                "customer_name": order.user.name if order.user else "",
                "customer_email": order.user.email if order.user else "",
                "total": round(order.total, 2),
                "seller_subtotal": seller_subtotal,
                "status": order.status,
                "address": order.address,
                "created_at": order.created_at,
                "payment_method": order.payment_method,
                "payment_status": order.payment_status,
                "paid_at": order.paid_at,
                "items": items_json,
            }
        )
    return results


@router.get("/{order_id}", response_model=OrderOut)
def get_order(
    order_id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return one of the current user's orders. Someone else's order is 404."""
    order = _orders(db).filter(Order.id == order_id, Order.user_id == user.id).first()
    if order is None:
        raise HTTPException(status_code=404, detail="Order not found")
    return _order_json(order)


@router.put("/{order_id}/status", response_model=OrderOut)
def update_order_status(
    order_id: int,
    body: OrderStatusUpdate,
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Seller updates an order that contains one of their products.

    Cancelling an order that is not already cancelled puts the stock back.
    """
    order = _orders(db).filter(Order.id == order_id).first()
    if order is None or not _seller_can_see(order, seller):
        raise HTTPException(status_code=404, detail="Order not found")
    try:
        if body.status == "cancelled" and order.status != "cancelled":
            for item in order.items:
                if item.product is not None:
                    item.product.stock += item.quantity
        order.status = body.status
        db.commit()
    except Exception:
        db.rollback()
        raise

    saved = _orders(db).filter(Order.id == order_id).first()
    return _order_json(saved)


@router.put("/{order_id}/payment", response_model=OrderOut)
def update_order_payment(
    order_id: int,
    body: OrderPaymentUpdate,
    seller: User = Depends(get_current_seller),
    db: Session = Depends(get_db),
):
    """Seller marks an order's payment as paid or pending.

    Only for orders that contain one of that seller's products (404 otherwise).
    Cancelled orders cannot be marked paid (400).
    """
    order = _orders(db).filter(Order.id == order_id).first()
    if order is None or not _seller_can_see(order, seller):
        raise HTTPException(status_code=404, detail="Order not found")

    if order.status == "cancelled" and body.payment_status == "paid":
        raise HTTPException(status_code=400, detail="Cancelled orders cannot be marked paid")

    try:
        order.payment_status = body.payment_status
        if body.payment_status == "paid":
            if not order.paid_at:
                order.paid_at = datetime.now(timezone.utc).replace(tzinfo=None)
        elif body.payment_status == "pending":
            order.paid_at = None
        db.commit()
    except Exception:
        db.rollback()
        raise

    saved = _orders(db).filter(Order.id == order_id).first()
    return _order_json(saved)
