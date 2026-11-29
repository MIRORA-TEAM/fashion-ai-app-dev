"""Database engine and sessions.

DATABASE_URL comes from the environment (see .env). The default is a SQLite
file next to this package so the same code can later point at PostgreSQL.
"""

import os
from collections.abc import Generator

from dotenv import load_dotenv
from sqlalchemy import create_engine, event
from sqlalchemy.orm import DeclarativeBase, Session, sessionmaker

load_dotenv()

DATABASE_URL = os.environ.get("DATABASE_URL", "sqlite:///./mirora.db")

if DATABASE_URL.startswith("postgres://"):
    DATABASE_URL = "postgresql+psycopg2://" + DATABASE_URL[len("postgres://"):]
elif DATABASE_URL.startswith("postgresql://"):
    DATABASE_URL = "postgresql+psycopg2://" + DATABASE_URL[len("postgresql://"):]

_is_sqlite = DATABASE_URL.startswith("sqlite")
_engine_kwargs = {}
if _is_sqlite:
    _engine_kwargs["connect_args"] = {"check_same_thread": False}
else:
    _engine_kwargs["pool_pre_ping"] = True

engine = create_engine(DATABASE_URL, **_engine_kwargs)
SessionLocal = sessionmaker(bind=engine, autoflush=False, autocommit=False)


class Base(DeclarativeBase):
    pass


@event.listens_for(engine, "connect")
def _enable_sqlite_foreign_keys(dbapi_connection, _connection_record) -> None:
    """SQLite ignores foreign keys unless this pragma is set on every connection."""
    if engine.dialect.name == "sqlite":
        cursor = dbapi_connection.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()


def get_db() -> Generator[Session, None, None]:
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def migrate_db(target_engine=None) -> None:
    """Safely add missing columns to existing tables for backwards compatibility."""
    from sqlalchemy import inspect, text

    eng = target_engine or engine
    inspector = inspect(eng)
    table_names = inspector.get_table_names()
    if "orders" in table_names:
        columns = {col["name"] for col in inspector.get_columns("orders")}
        with eng.begin() as conn:
            if "payment_method" not in columns:
                conn.execute(
                    text("ALTER TABLE orders ADD COLUMN payment_method VARCHAR(20) DEFAULT 'cod' NOT NULL")
                )
            if "payment_status" not in columns:
                conn.execute(
                    text("ALTER TABLE orders ADD COLUMN payment_status VARCHAR(20) DEFAULT 'pending' NOT NULL")
                )
            if "paid_at" not in columns:
                conn.execute(
                    text("ALTER TABLE orders ADD COLUMN paid_at TIMESTAMP")
                )

