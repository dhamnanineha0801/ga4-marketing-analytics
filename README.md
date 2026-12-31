# GA4 Marketing Analytics Pipeline

A small, tested marketing data pipeline. It turns raw Google Analytics 4 events into one daily channel performance table, ready for a Power BI dashboard.

**Tools:** BigQuery, dbt, Airflow, GitHub Actions, Power BI

> Personal learning project built on Google's public sample data. It is not a production system.

## Status

<!-- Tick a box only when that stage works. -->

- [x] BigQuery project and dbt connection
- [x] Five dbt models with 16 tests
- [x] Airflow DAG
- [x] GitHub Actions check on pull requests
- [x] Power BI dashboard

## What it answers

- Which channels bring sessions, orders and revenue?
- Where do shoppers drop out between viewing a product and buying?
- How does channel revenue change when credit goes to the session's source instead of the user's first source?

## How it works

```mermaid
flowchart LR
    A[GA4 public sample] --> B[stg_ga4__events]
    B --> C[fct_sessions]
    B --> D[fct_orders]
    C --> E[mart_channel_daily]
    D --> E
    E --> G[Power BI]
    F[dim_date] --> G
```

Airflow is set up to run the build daily. GitHub Actions builds and tests each pull request in a temporary dataset, then deletes it.

## Data models

| Model | One row per | Purpose |
| --- | --- | --- |
| `stg_ga4__events` | Event | Flattens and cleans the raw GA4 data |
| `fct_sessions` | Session | Channel, device and funnel steps |
| `fct_orders` | Transaction | Orders with duplicates removed |
| `dim_date` | Day | Calendar for reporting |
| `mart_channel_daily` | Day, session channel, first-user channel and device | Reporting table |

## Design choices

- **Session key:** GA4 session IDs are only unique within a user, so the key combines the user ID and the session ID.
- **Duplicate orders:** only the first purchase event for each transaction ID is kept.
- **No double counting:** orders are summed to session level before they are joined to sessions.
- **Counts, not rates:** the mart stores counts, and Power BI calculates the rates.
- **One channel definition:** the channel rules live in a single dbt macro.

## Data quality

The project has 16 dbt tests. They check for unique keys, missing values, valid channel names and links between tables. Two custom tests check that:

- the mart has one row per combination of its grain
- sessions, orders and revenue in the mart match the fact tables

A third custom test gives a warning, not a failure. It lists purchases left out because an ID is missing.

## Results

<!-- Replace every TODO with a number from your own BigQuery project, then remove this comment. -->

Data period: 1 November 2020 to 31 January 2021

| Measure | Value |
| --- | --- |
| Raw events | 4,295,584 |
| Sessions | 360,129 |
| Orders | 4,451 |
| Revenue (USD) | 307,640.00 |
| Purchase events excluded for missing IDs | 906 |

**Main finding:** 
- About four in five sessions that viewed a product did not add one to the cart, the largest drop in the funnel.
- 26% of sessions had no recorded traffic source and produced only one order. This gap should be resolved before comparing channels.

<!-- Remove the comment marks around each image after you upload it to docs/images.-->

### Lineage
![dbt lineage](docs/images/lineage.png)

### Airflow run
![Airflow run](docs/images/airflow_run.png)

### Test catching a mistake
**Failed check**
![Failed check](docs/images/ci_failed.png)

**Passed check**
![Passed check](docs/images/ci_passed.png)

### Dashboard
![Power BI dashboard](docs/images/dashboard.png)

## Run it yourself

You need a Google Cloud project, a service account with the **BigQuery Data Editor** and **BigQuery User** roles, and [uv](https://docs.astral.sh/uv/).

1. Set two environment variables, or add them as Codespaces secrets: `GCP_PROJECT_ID` and `GCP_SA_KEY` (the contents of the service account JSON key).
2. Install and build:

```bash
uv venv --python 3.12 .venv-dbt
uv pip install --python .venv-dbt/bin/python -r requirements.txt
source env.sh
source .venv-dbt/bin/activate
dbt debug
dbt build
```

Never commit the service account key. JSON files are excluded in `.gitignore`.

## Project structure

```text
.
├── .github/workflows/dbt_ci.yml   # check on pull requests
├── airflow/dags/                  # daily DAG
├── docs/images/                   # screenshots
├── macros/                        # shared SQL
├── models/
│   ├── staging/                   # cleaned events
│   └── marts/                     # facts, dates and reporting table
├── tests/                         # custom data tests
├── dbt_project.yml
├── profiles.yml                   # reads secrets from the environment
├── env.sh
└── requirements.txt
```

## Limitations

- The sample data is fixed and obfuscated, so a daily run rebuilds the same result.
- There is no advertising cost, so the project cannot calculate CPA or ROAS.
- The channel rules are simplified and are not GA4's official channel grouping.
- The funnel counts sessions that contain each step. It does not check the order of the steps.
- It is built for the BigQuery sandbox, so tables are rebuilt in full and are not partitioned.

## Data source

[GA4 sample ecommerce dataset](https://developers.google.com/analytics/bigquery/web-ecommerce-demo-dataset), published by Google from the Google Merchandise Store.

## Author

Neha Dhamnani: [LinkedIn](https://linkedin.com/in/neha-dhamnani) | [GitHub](https://github.com/dhamnanineha0801)
