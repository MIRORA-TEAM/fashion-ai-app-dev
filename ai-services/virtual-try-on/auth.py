"""Password hashing and JWT checks.

SECRET_KEY is read from the environment when a token is created or checked.
The rest of the API still starts if the variable is missing; auth calls fail
with a clear error instead.
"""

import os
from datetime import datetime, timedelta, timezone

import bcrypt
import jwt
from dotenv import load_dotenv
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from database import get_db
from models import User

ALGORITHM = "HS256"
TOKEN_HOURS = 24
_bearer = HTTPBearer(auto_error=False)


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


def verify_password(password: str, password_hash: str) -> bool:
    return bcrypt.checkpw(password.encode("utf-8"), password_hash.encode("utf-8"))


def _secret_key() -> str:
    load_dotenv()
    key = os.environ.get("SECRET_KEY", "").strip()
    if not key:
        raise HTTPException(status_code=500, detail="SECRET_KEY is not set")
    return key


def create_access_token(user_id: int) -> str:
    """Sign a bearer token that expires 24 hours from now."""
    payload = {
        "sub": str(user_id),
        "exp": datetime.now(timezone.utc) + timedelta(hours=TOKEN_HOURS),
    }
    return jwt.encode(payload, _secret_key(), algorithm=ALGORITHM)


def _user_id_from_token(token: str) -> int:
    try:
        payload = jwt.decode(token, _secret_key(), algorithms=[ALGORITHM])
        return int(payload["sub"])
    except (jwt.PyJWTError, KeyError, TypeError, ValueError):
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired token",
            headers={"WWW-Authenticate": "Bearer"},
        )


def get_current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(_bearer),
    db: Session = Depends(get_db),
) -> User:
    """Return the user for a valid bearer token, or 401."""
    if credentials is None or credentials.scheme.lower() != "bearer" or not credentials.credentials:
        raise HTTPException(
            status_code=401,
            detail="Not authenticated",
            headers={"WWW-Authenticate": "Bearer"},
        )
    user = db.get(User, _user_id_from_token(credentials.credentials))
    if user is None:
        raise HTTPException(
            status_code=401,
            detail="Not authenticated",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return user


def get_current_seller(user: User = Depends(get_current_user)) -> User:
    """Same as get_current_user, then 403 unless the role is seller."""
    if user.role != "seller":
        raise HTTPException(status_code=403, detail="Seller account required")
    return user
