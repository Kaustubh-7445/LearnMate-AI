import asyncio
import os
import sys
from logging.config import fileConfig

from sqlalchemy import pool
from sqlalchemy.ext.asyncio import async_engine_from_config

from alembic import context

# Add backend directory to sys.path to allow imports from app
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from app.core.config import settings
from app.models import Base

# this is the Alembic Config object, which provides access to the values within the .ini file in use.
config = context.config

# Interpret the config file for Python logging. This line sets up loggers basically.
if config.config_file_name is not None:
    fileConfig(config.config_file_name)

# Set target metadata for autogenerate support
target_metadata = Base.metadata


def get_url() -> str:
    """
    Get the database URL from settings.
    Probes the database host to verify if it is reachable,
    falling back to SQLite if the database is offline.
    """
    url = settings.DATABASE_URL
    
    if "postgresql" in url:
        import socket
        from urllib.parse import urlparse
        
        try:
            # Parse host and port to probe connection
            # Replace prefix temporarily to work with urlparse
            temp_url = url.replace("postgresql+asyncpg://", "http://")
            parsed = urlparse(temp_url)
            host = parsed.hostname or "127.0.0.1"
            port = parsed.port or 5432
            
            # If hostname is internal Docker "db" and we are running outside Docker, connect to localhost instead
            if host == "db":
                host = "127.0.0.1"
            
            # Probe socket connection
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            s.settimeout(1)
            s.connect((host, port))
            s.close()
            
            # If probe was successful and original host was "db", rewrite to localhost
            if parsed.hostname == "db":
                url = url.replace("@db:", "@localhost:")
        except Exception:
            # Fallback to local sqlite
            url = "sqlite+aiosqlite:///./learnmate.db"
            
    return url


def run_migrations_offline() -> None:
    """Run migrations in 'offline' mode.

    This configures the context with just a URL
    and not an Engine, though an Engine is acceptable
    here as well.  By skipping the Engine creation
    we don't even need a DBAPI to be available.

    Calls to context.execute() here emit the given string to the
    script output.

    """
    url = get_url()
    context.configure(
        url=url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
    )

    with context.begin_transaction():
        context.run_migrations()


def do_run_migrations(connection) -> None:
    context.configure(connection=connection, target_metadata=target_metadata)

    with context.begin_transaction():
        context.run_migrations()


async def run_migrations_online() -> None:
    """Run migrations in 'online' mode.

    In this scenario we need to create an Engine
    and associate a connection with the context.

    """
    ini_section = config.get_section(config.config_ini_section, {})
    ini_section["sqlalchemy.url"] = get_url()

    connectable = async_engine_from_config(
        ini_section,
        prefix="sqlalchemy.",
        poolclass=pool.NullPool,
    )

    async with connectable.connect() as connection:
        await connection.run_sync(do_run_migrations)

    await connectable.dispose()


if context.is_offline_mode():
    run_migrations_offline()
else:
    asyncio.run(run_migrations_online())
