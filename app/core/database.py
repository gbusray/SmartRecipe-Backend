from typing import Generator
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from app.core.config import settings

# Create the SQLAlchemy engine with connection pool health checks (pool_pre_ping)
engine = create_engine(
    settings.database_url,
    pool_pre_ping=True,
)

# Session factory for creating isolated database transactions per request
SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

# Base class inherited by all SQLAlchemy ORM models
Base = declarative_base()


def get_db() -> Generator[Session, None, None]:
    """Yields a database session per HTTP request and closes it afterward."""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()