import csv
import logging
import uuid
from datetime import datetime, timezone
from pathlib import Path

from sqlalchemy import text

from ingestion.database import get_engine
from ingestion.schemas import SOURCE_SCHEMAS

logger = logging.getLogger(__name__)


class CSVValidationError(Exception):
    """Raised when source CSV validation fails."""


def validate_csv(file_path: Path, expected_columns: list[str]) -> int:

    if not file_path.exists():
        raise FileNotFoundError(f"Source file not found: {file_path}")

    if file_path.stat().st_size == 0:
        raise CSVValidationError(f"Source file is empty: {file_path}")

    with file_path.open(
        mode="r",
        encoding="utf-8-sig",
        newline=""
    ) as file:

        reader = csv.reader(file)
        actual_columns = next(reader, None)

        if actual_columns != expected_columns:
            raise CSVValidationError(
                f"Schema mismatch in {file_path.name}. "
                f"Expected: {expected_columns}. "
                f"Received: {actual_columns}"
            )

        row_count = sum(1 for _ in reader)

    if row_count == 0:
        raise CSVValidationError(
            f"No data records found in {file_path}"
        )

    return row_count


def create_audit_record(
    engine,
    run_id,
    filename,
    table_name,
    status,
    started_at,
    rows_loaded=0,
    error_message=None,
):
    """Insert an ingestion audit record."""

    with engine.begin() as connection:
        connection.execute(
            text("""
                INSERT INTO raw.ingestion_audit (
                    run_id,
                    source_file,
                    target_table,
                    status,
                    rows_loaded,
                    started_at,
                    completed_at,
                    error_message
                )
                VALUES (
                    :run_id,
                    :source_file,
                    :target_table,
                    :status,
                    :rows_loaded,
                    :started_at,
                    :completed_at,
                    :error_message
                )
            """),
            {
                "run_id": run_id,
                "source_file": filename,
                "target_table": table_name,
                "status": status,
                "rows_loaded": rows_loaded,
                "started_at": started_at,
                "completed_at": (
                    datetime.now(timezone.utc)
                    if status in ("SUCCESS", "FAILED")
                    else None
                ),
                "error_message": error_message,
            },
        )


def load_csv_to_postgres(
    file_path: Path,
    table_name: str,
    columns: list[str],
    run_id,
) -> int:

    engine = get_engine()

    started_at = datetime.now(timezone.utc)
    expected_rows = 0
    audit_started = False

    try:
        create_audit_record(
            engine,
            run_id,
            file_path.name,
            table_name,
            "STARTED",
            started_at,
        )
        audit_started = True

        expected_rows = validate_csv(file_path, columns)

        column_sql = ", ".join(
            f'"{column}"' for column in columns
        )

        copy_sql = f"""
            COPY raw."{table_name}" ({column_sql})
            FROM STDIN
            WITH (
                FORMAT CSV,
                HEADER TRUE,
                NULL ''
            )
        """

        with engine.begin() as connection:

            connection.execute(
                text(f'TRUNCATE TABLE raw."{table_name}"')
            )

            dbapi_connection = (
                connection.connection.driver_connection
            )

            with dbapi_connection.cursor() as cursor:
                with file_path.open(
                    mode="r",
                    encoding="utf-8-sig",
                    newline=""
                ) as csv_file:

                    cursor.copy_expert(copy_sql, csv_file)

            actual_rows = connection.execute(
                text(
                    f'SELECT COUNT(*) FROM raw."{table_name}"'
                )
            ).scalar_one()

            if actual_rows != expected_rows:
                raise RuntimeError(
                    f"Row count mismatch for {table_name}: "
                    f"expected {expected_rows}, "
                    f"loaded {actual_rows}"
                )

        create_audit_record(
            engine,
            run_id,
            file_path.name,
            table_name,
            "SUCCESS",
            started_at,
            actual_rows,
        )

        logger.info(
            "Successfully loaded %s: %s rows",
            table_name,
            actual_rows,
        )

        return actual_rows

    except Exception as exc:

        if audit_started:
            try:
                create_audit_record(
                    engine,
                    run_id,
                    file_path.name,
                    table_name,
                    "FAILED",
                    started_at,
                    0,
                    str(exc)[:5000],
                )
            except Exception:
                logger.exception(
                    "Could not write failure audit for %s",
                    table_name,
                )

        logger.exception("Failed to load table: %s", table_name)
        raise

    finally:
        engine.dispose()


def load_all_datasets(data_directory: Path) -> dict[str, int]:

    run_id = uuid.uuid4()
    results = {}

    logger.info("Ingestion run ID: %s", run_id)

    for filename, config in SOURCE_SCHEMAS.items():

        file_path = data_directory / filename

        logger.info("Starting ingestion: %s", filename)

        rows_loaded = load_csv_to_postgres(
            file_path=file_path,
            table_name=config["table"],
            columns=config["columns"],
            run_id=run_id,
        )

        results[config["table"]] = rows_loaded

    return results
