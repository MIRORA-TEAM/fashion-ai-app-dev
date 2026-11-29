"""Saved try-on results for the logged-in user."""

import uuid
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile
from fastapi.responses import FileResponse
from sqlalchemy.orm import Session, joinedload

from auth import get_current_user
from database import get_db
from models import Product, SavedTryOn, User
from routers.products_router import product_json
from schemas import SavedTryOnOut

router = APIRouter(prefix="/try-ons", tags=["try-ons"])

BASE_DIR = Path(__file__).resolve().parent.parent
UPLOAD_DIR = BASE_DIR / "saved_results"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

MAX_FILE_SIZE = 5 * 1024 * 1024  # 5 MB
ALLOWED_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp"}
ALLOWED_MIME_TYPES = {"image/png", "image/jpeg", "image/jpg", "image/webp"}
DISALLOWED_EXTENSIONS = {
    ".txt",
    ".pdf",
    ".exe",
    ".doc",
    ".docx",
    ".zip",
    ".tar",
    ".gz",
    ".json",
    ".html",
    ".csv",
    ".mp4",
}


def _tryon_json(saved: SavedTryOn) -> dict:
    return {
        "id": str(saved.id),
        "user_id": str(saved.user_id),
        "product_id": str(saved.product_id) if saved.product_id is not None else None,
        "garment_name": saved.garment_name,
        "image_url": f"/try-ons/{saved.id}/image",
        "created_at": saved.created_at,
        "product": product_json(saved.product) if saved.product is not None else None,
    }


@router.post("/save", response_model=SavedTryOnOut, status_code=201)
def save_try_on(
    image: UploadFile = File(...),
    product_id: str | None = Form(None),
    garment_name: str | None = Form(None),
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Save a try-on image result. Returns 201 with the saved item."""
    filename = image.filename or ""
    ext = Path(filename).suffix.lower()
    content_type = (image.content_type or "").lower()

    if (
        ext in DISALLOWED_EXTENSIONS
        or content_type.startswith("text/")
        or content_type.startswith("video/")
        or content_type.startswith("audio/")
        or content_type in ("application/pdf", "application/json")
    ):
        raise HTTPException(
            status_code=400,
            detail="Only PNG, JPG, JPEG, and WEBP images are allowed",
        )

    if ext not in ALLOWED_EXTENSIONS and content_type not in ALLOWED_MIME_TYPES:
        raise HTTPException(
            status_code=400,
            detail="Only PNG, JPG, JPEG, and WEBP images are allowed",
        )

    content = image.file.read()
    if len(content) > MAX_FILE_SIZE:
        raise HTTPException(status_code=400, detail="Image exceeds the 5 MB limit")
    if len(content) == 0:
        raise HTTPException(status_code=400, detail="Empty image file")

    parsed_product_id: int | None = None
    product = None
    if product_id is not None and product_id.strip() not in ("", "null", "undefined"):
        try:
            parsed_product_id = int(product_id.strip())
        except ValueError:
            raise HTTPException(status_code=400, detail="Unknown product_id")
        product = db.get(Product, parsed_product_id)
        if product is None:
            raise HTTPException(status_code=400, detail="Unknown product_id")

    name = (garment_name or "").strip()
    if not name and product is not None:
        name = product.name

    if ext in (".png", ".jpg", ".jpeg", ".webp"):
        target_ext = ".jpg" if ext == ".jpeg" else ext
    elif "png" in content_type:
        target_ext = ".png"
    elif "webp" in content_type:
        target_ext = ".webp"
    elif "jpeg" in content_type or "jpg" in content_type:
        target_ext = ".jpg"
    else:
        target_ext = ".png"

    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    unique_filename = f"{uuid.uuid4().hex}{target_ext}"
    file_path = UPLOAD_DIR / unique_filename
    file_path.write_bytes(content)

    saved = SavedTryOn(
        user_id=user.id,
        product_id=parsed_product_id,
        garment_name=name,
        result_image_path=str(file_path),
    )
    try:
        db.add(saved)
        db.commit()
        db.refresh(saved)
    except Exception:
        db.rollback()
        file_path.unlink(missing_ok=True)
        raise

    if product is not None:
        saved.product = product

    return _tryon_json(saved)


@router.get("", response_model=list[SavedTryOnOut])
def list_try_ons(
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """List the current user's saved results, newest first."""
    items = (
        db.query(SavedTryOn)
        .options(joinedload(SavedTryOn.product).joinedload(Product.category))
        .filter(SavedTryOn.user_id == user.id)
        .order_by(SavedTryOn.created_at.desc(), SavedTryOn.id.desc())
        .all()
    )
    return [_tryon_json(item) for item in items]


@router.get("/{id}/image")
def get_try_on_image(
    id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return the saved image file for its owner. Other users get 404."""
    item = db.query(SavedTryOn).filter(SavedTryOn.id == id).first()
    if item is None or item.user_id != user.id:
        raise HTTPException(status_code=404, detail="Saved try-on not found")

    file_path = Path(item.result_image_path)
    if not file_path.is_absolute():
        file_path = BASE_DIR / file_path
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="Image file not found")

    suffix = file_path.suffix.lower()
    media_type_map = {
        ".png": "image/png",
        ".jpg": "image/jpeg",
        ".jpeg": "image/jpeg",
        ".webp": "image/webp",
    }
    media_type = media_type_map.get(suffix, "image/png")
    return FileResponse(file_path, media_type=media_type)


@router.get("/{id}", response_model=SavedTryOnOut)
def get_try_on(
    id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Return a single saved try-on for its owner. Other users get 404."""
    item = (
        db.query(SavedTryOn)
        .options(joinedload(SavedTryOn.product).joinedload(Product.category))
        .filter(SavedTryOn.id == id)
        .first()
    )
    if item is None or item.user_id != user.id:
        raise HTTPException(status_code=404, detail="Saved try-on not found")
    return _tryon_json(item)


@router.delete("/{id}")
def delete_try_on(
    id: int,
    user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Delete the saved try-on row and its file. Other users get 404."""
    item = db.query(SavedTryOn).filter(SavedTryOn.id == id).first()
    if item is None or item.user_id != user.id:
        raise HTTPException(status_code=404, detail="Saved try-on not found")

    file_path = Path(item.result_image_path)
    if not file_path.is_absolute():
        file_path = BASE_DIR / file_path

    db.delete(item)
    db.commit()

    file_path.unlink(missing_ok=True)
    return {"ok": True}
