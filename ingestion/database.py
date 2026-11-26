import logging

from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine

from ingestion.config import settings

logger = logging.getLogger(__name__)


def get_engine() -> Engine:
    """Create a PostgreSQL SQLAlchemy engine."""

    return create_engine(
        settings.database_url,
        pool_pre_ping=True,
        pool_size=5,
        max_overflow=10,
        echo=False,
    )


def test_connection() -> None:
    """Verify PostgreSQL connectivity."""

    engine = get_engine()

    try:
        with engine.connect() as connection:
            result = connection.execute(
                text("""
                    SELECT
                        current_database(),
                        current_user,
                        version()
                """)
            )

            database, user, version = result.fetchone()

            logger.info("Database connection successful")
            print(f"Database: {database}")
            print(f"User: {user}")
            print(f"PostgreSQL: {version.split(',')[0]}")

    finally:
        engine.dispose()


if __name__ == "__main__":
    logging.basicConfig(level=logging.INFO)
    test_connection()
