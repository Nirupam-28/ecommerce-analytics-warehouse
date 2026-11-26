
# E-Commerce Analytics Warehouse

An end-to-end data engineering project that transforms raw Brazilian e-commerce data into an analytics-ready data warehouse and interactive business intelligence dashboards.

Built using Python, PostgreSQL, Apache Airflow, dbt and Metabase.

## Project Overview

This project implements a complete ETL pipeline using the Brazilian Olist E-Commerce dataset.

It ingests raw CSV files, loads them into PostgreSQL, transforms the data through dbt, orchestrates the workflow using Apache Airflow, and presents business insights through Metabase dashboards.

### Key Project Metrics

| Metric | Result |
|---|---:|
| Raw source tables | 9 |
| Raw records ingested | 1,550,922 |
| dbt models | 20 |
| dbt data tests | 41 |
| Successful dbt build operations | 61 |
| Airflow pipeline tasks | 2 |
| Metabase dashboard visualizations | 6 |

## Architecture

```mermaid
flowchart TD
    A["Olist E-Commerce CSV Dataset"] --> B["Python Ingestion"]
    B --> C[("PostgreSQL Raw Schema")]
    C --> D["dbt Transformations"]
    D --> E["Staging Models"]
    E --> F["Intermediate Models"]
    F --> G["Analytics Marts"]
    G --> H["Metabase Dashboard"]

    I["Apache Airflow"] --> B
    I --> D
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data ingestion and loading |
| PostgreSQL | Relational data warehouse |
| Apache Airflow | Workflow orchestration |
| dbt Core | SQL transformations and data testing |
| Metabase | Business intelligence and visualization |
| Docker | Containerized services |
| SQL | Data modeling and analytics |
| Pandas | Data processing |
| Pytest | Python testing |

## Data Source

The project uses the Brazilian Olist E-Commerce public dataset.

It contains information about customers, orders, products, sellers, payments, reviews, geolocation and product categories.

### Source Tables

1. Customers
2. Orders
3. Order Items
4. Order Payments
5. Products
6. Sellers
7. Order Reviews
8. Geolocation
9. Product Category Translation

The dataset contains approximately 1.55 million records across the nine source tables.

The raw dataset is not included in this repository. Download it separately and place the CSV files under `data/raw/olist/`.

## Data Engineering Pipeline

### 1. Data Ingestion

Python-based ingestion modules handle:

- Reading source CSV files.
- Loading data into PostgreSQL.
- Database connectivity and configuration.
- Table creation and loading operations.
- Logging and ingestion execution.

### 2. Data Warehouse

PostgreSQL stores the ingested source data and transformed analytics models.

The project uses separate layers for raw data and analytical transformations.

### 3. dbt Transformations

dbt organizes transformations into three layers:

- **Staging:** Source cleaning, standardization and type casting.
- **Intermediate:** Business logic and reusable transformations.
- **Marts:** Analytics-ready fact tables, dimensions and aggregate models.

The project contains 20 dbt models and 41 data tests.

Key models include:

- `fct_orders`
- `fct_order_items`
- `dim_customers`
- `dim_products`
- `dim_sellers`
- `agg_monthly_revenue`
- `agg_product_performance`
- `agg_delivery_performance`

### 4. Airflow Orchestration

Apache Airflow orchestrates the end-to-end pipeline through the `ecommerce_analytics_pipeline` DAG.

Execution sequence:

1. `run_ingestion` — Executes the Python ingestion process.
2. `dbt_build` — Runs dbt transformations and data tests.

The DAG is configured for daily execution.

### 5. Business Intelligence

Metabase connects to the PostgreSQL analytics warehouse and provides an interactive business dashboard.

Dashboard visualizations include:

1. Total Revenue
2. Total Orders
3. Average Order Value
4. Monthly Revenue Trend
5. Top 10 Product Categories by Revenue
6. On-Time Delivery Rate

## Data Quality and Validation

Data quality is validated through dbt tests and SQL reconciliation checks.

Examples include:

- Primary key uniqueness.
- Not-null validations.
- Relationship checks.
- Revenue reconciliation.
- Duplicate order detection.
- Delivery performance validation.

The latest successful dbt build completed with:

```text
PASS=61
WARN=0
ERROR=0
SKIP=0
NO-OP=0
TOTAL=61
```

## Business Metrics

The warehouse supports analysis of:

- Total order revenue.
- Product and freight revenue.
- Monthly revenue trends.
- Product category performance.
- Average order value.
- Order payment behavior.
- Delivery performance.
- Customer and seller analytics.

**Note:** The source dataset uses Brazilian Real (BRL) as its currency.

## Repository Structure

```text
ecommerce-analytics-warehouse/
│
├── airflow/
│   ├── dags/
│   ├── dbt_profiles/
│   └── plugins/
│
├── data/
│   ├── raw/
│   └── sample/
│
├── dbt_project/
│   ├── models/
│   │   ├── staging/
│   │   ├── intermediate/
│   │   └── marts/
│   ├── macros/
│   ├── seeds/
│   └── tests/
│
├── infrastructure/
│   └── docker/
│       ├── airflow/
│       └── docker-compose.yml
│
├── ingestion/
│   ├── config.py
│   ├── database.py
│   ├── loader.py
│   ├── schemas.py
│   └── run_ingestion.py
│
├── sql/
│   └── initialization/
│
├── tests/
│   ├── integration/
│   └── unit/
│
├── monitoring/
├── docs/
├── requirements.txt
├── .gitignore
└── README.md
```

## Getting Started

### Prerequisites

- Python 3.11 or compatible version.
- PostgreSQL.
- Docker and Docker Compose.
- Apache Airflow.
- dbt Core and dbt-postgres.
- Metabase.

### 1. Clone the repository

```bash
git clone https://github.com/Nirupam-28/ecommerce-analytics-warehouse.git

cd ecommerce-analytics-warehouse
```

### 2. Create a Python virtual environment

```bash
python -m venv .venv

source .venv/bin/activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Configure environment variables

Create a local `.env` file using the required PostgreSQL connection settings.

```env
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_DB=ecommerce_warehouse
POSTGRES_USER=your_postgres_user
POSTGRES_PASSWORD=your_postgres_password

PROJECT_NAME=ecommerce_analytics_warehouse
ENVIRONMENT=development
```

Never commit credentials or your local `.env` file.

### 5. Configure the source dataset

Download the Olist dataset and place its CSV files in:

```text
data/raw/olist/
```

### 6. Run ingestion

```bash
python -m ingestion.run_ingestion
```

### 7. Run dbt transformations

Configure the dbt profile using the PostgreSQL connection settings, then execute:

```bash
cd dbt_project

dbt debug

dbt build
```

### 8. Start orchestration and visualization services

The repository includes Docker configuration for Airflow and its supporting services. Configure the required database, Docker network and Airflow image dependencies before starting the services.

Metabase can then be connected to the PostgreSQL warehouse to explore the analytics marts.

## Future Enhancements

- Incremental dbt models.
- Slowly Changing Dimensions (SCD Type 2).
- Automated data quality monitoring.
- CI/CD using GitHub Actions.
- Cloud deployment using AWS.
- Advanced dashboard filters and business KPIs.

## Author

**Nirupam Reddy**

Data Engineering | Python | SQL | PostgreSQL | dbt | Apache Airflow

GitHub: [Nirupam-28](https://github.com/Nirupam-28)
