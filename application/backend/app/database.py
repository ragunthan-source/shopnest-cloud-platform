import time
from sqlalchemy import create_engine, text
from sqlalchemy.orm import declarative_base, sessionmaker, Session
from app.config import settings
from app.utils.logging import logger

# Construct database engine with resilient connection pooling
database_url = settings.DATABASE_URL

# Support sqlite in-memory for testing if specified
if database_url.startswith("sqlite"):
    from sqlalchemy.pool import StaticPool
    connect_args = {"check_same_thread": False}
    pool_kwargs = {"poolclass": StaticPool}
else:
    connect_args = {}
    pool_kwargs = {
        "pool_size": 10,
        "max_overflow": 20,
        "pool_pre_ping": True,
        "pool_recycle": 300,
    }

engine = create_engine(
    database_url,
    connect_args=connect_args,
    **pool_kwargs
)

SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


def get_db():
    """FastAPI dependency yielding a managed transactional database session."""
    db: Session = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def check_database_connection(timeout_seconds: float = 3.0) -> bool:
    """Verifies live database connectivity for Kubernetes readiness probes."""
    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
            return True
    except Exception as exc:
        logger.warning(f"Database readiness ping failed: {str(exc)}")
        return False
