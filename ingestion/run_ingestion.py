import logging
from pathlib import Path

from ingestion.config import PROJECT_ROOT
from ingestion.loader import load_all_datasets


def configure_logging():
    log_directory = PROJECT_ROOT / "logs"
    log_directory.mkdir(parents=True, exist_ok=True)

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
        handlers=[
            logging.StreamHandler(),
            logging.FileHandler(
                log_directory / "ingestion.log",
                encoding="utf-8"
            ),
        ],
        force=True,
    )


def main():
    configure_logging()

    logger = logging.getLogger(__name__)

    data_directory = PROJECT_ROOT / "data" / "raw" / "olist"

    logger.info("=" * 60)
    logger.info("ECOMMERCE DATA INGESTION STARTED")
    logger.info("=" * 60)

    results = load_all_datasets(data_directory)

    total_rows = sum(results.values())

    logger.info("=" * 60)
    logger.info("INGESTION SUMMARY")
    logger.info("=" * 60)

    for table, rows in results.items():
        logger.info("%-35s | %12s rows", table, f"{rows:,}")

    logger.info("-" * 60)
    logger.info("Total datasets loaded: %s", len(results))
    logger.info("Total rows loaded: %s", f"{total_rows:,}")
    logger.info("INGESTION COMPLETED SUCCESSFULLY")


if __name__ == "__main__":
    main()
