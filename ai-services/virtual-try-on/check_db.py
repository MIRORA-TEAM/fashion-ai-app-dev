"""Check database connectivity, dialect, and table row counts."""

from sqlalchemy import inspect, text

from database import engine, migrate_db
from models import Base


def check_db() -> None:
    Base.metadata.create_all(bind=engine)
    migrate_db(engine)
    print(f"Dialect: {engine.dialect.name}")
    inspector = inspect(engine)
    table_names = sorted(inspector.get_table_names())
    with engine.connect() as conn:
        for table_name in table_names:
            count = conn.execute(text(f'SELECT COUNT(*) FROM "{table_name}"')).scalar()
            print(f"{table_name}: {count}")


if __name__ == "__main__":
    check_db()
