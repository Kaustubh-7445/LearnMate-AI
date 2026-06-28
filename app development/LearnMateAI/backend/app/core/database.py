import logging
import asyncio
from collections.abc import AsyncGenerator
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy.orm import DeclarativeBase
from sqlalchemy import text
from app.core.config import settings

logger = logging.getLogger("learnmate")

# Dynamically select connection string: check if host is "db" (docker internal) and running on host
db_url = settings.DATABASE_URL
if "sqlite" not in db_url:
    # If running on host directly, "db" hostname cannot be resolved. Fallback to localhost or sqlite.
    if "@db:" in db_url:
        logger.warning("Docker hostname 'db' detected in DATABASE_URL while running locally. Switching to localhost Postgres.")
        db_url = db_url.replace("@db:", "@localhost:")

# Initial engine setup
engine = create_async_engine(
    db_url,
    echo=False,
    pool_size=10 if "sqlite" not in db_url else 5,
    max_overflow=5 if "sqlite" not in db_url else 0,
    pool_timeout=30,
)

# Async Session Factory
SessionLocal = async_sessionmaker(
    bind=engine,
    autocommit=False,
    autoflush=False,
    expire_on_commit=False,
)

class Base(DeclarativeBase):
    pass

async def get_db() -> AsyncGenerator[AsyncSession, None]:
    """
    Dependency injection helper to yield an asynchronous database session.
    Provides automatic fallback to a local SQLite database if connection fails.
    """
    global engine, SessionLocal
    
    try:
        async with SessionLocal() as session:
            # Probe connection
            await session.execute(text("SELECT 1"))
            yield session
    except Exception as e:
        # If connection fails and we are not already on sqlite, fall back to SQLite
        if "sqlite" not in str(engine.url):
            logger.warning(
                f"Database connection to Postgres failed ({e}). "
                f"Falling back to local SQLite database: learnmate.db"
            )
            # Recreate engine for sqlite fallback
            engine = create_async_engine(
                "sqlite+aiosqlite:///./learnmate.db",
                echo=False,
            )
            SessionLocal = async_sessionmaker(
                bind=engine,
                autocommit=False,
                autoflush=False,
                expire_on_commit=False,
            )
            
            # Try connecting to sqlite to initialize
            async with SessionLocal() as session:
                yield session
        else:
            logger.error(f"Database session error on sqlite fallback: {e}")
            raise
