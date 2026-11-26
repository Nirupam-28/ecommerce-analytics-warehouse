from datetime import datetime

from airflow import DAG
from airflow.operators.bash import BashOperator


PROJECT_DIR = "/opt/airflow/ecommerce"
DBT_PROJECT_DIR = f"{PROJECT_DIR}/dbt_project"
DBT_PROFILES_DIR = f"{PROJECT_DIR}/airflow/dbt_profiles"


with DAG(
    dag_id="ecommerce_analytics_pipeline",
    description="E-commerce data ingestion and dbt transformation pipeline",
    start_date=datetime(2026, 1, 1),
    schedule="@daily",
    catchup=False,
    tags=["ecommerce", "etl", "dbt"],
) as dag:

    run_ingestion = BashOperator(
        task_id="run_ingestion",
        bash_command="python -m ingestion.run_ingestion",
        cwd=PROJECT_DIR,
    )

    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command=(
            f"dbt build "
            f"--project-dir {DBT_PROJECT_DIR} "
            f"--profiles-dir {DBT_PROFILES_DIR}"
        ),
        cwd=PROJECT_DIR,
    )

    run_ingestion >> dbt_build
