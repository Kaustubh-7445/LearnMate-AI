# Make models discoverable by Alembic migrations
from app.core.database import Base
from app.models.user import User, Profile

__all__ = ["Base", "User", "Profile"]
