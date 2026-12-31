import os
from datetime import datetime, timedelta

from airflow.providers.standard.operators.bash import BashOperator
from airflow.sdk import DAG

PROJECT_DIR = os.environ["DBT_PROJECT_DIR"]
DBT = f"cd {PROJECT_DIR} && .venv-dbt/bin/dbt"

with DAG(
    dag_id="ga4_marketing_daily",
    description="Build and test the GA4 marketing marts",
    schedule="0 11 * * *",  # 11:00 UTC = 6:00 a.m. Toronto in winter
    start_date=datetime(2026, 12, 1),
    catchup=False,
    max_active_runs=1,
    default_args={"retries": 2, "retry_delay": timedelta(minutes=5)},
    tags=["dbt", "marketing"],
) as dag:
    check_connection = BashOperator(
        task_id="check_connection",
        bash_command=f"{DBT} debug --profiles-dir .",
    )
    build_staging = BashOperator(
        task_id="build_staging",
        bash_command=f"{DBT} build --select staging --profiles-dir .",
    )
    build_marts = BashOperator(
        task_id="build_marts",
        bash_command=f"{DBT} build --select marts --profiles-dir .",
    )

    check_connection >> build_staging >> build_marts
