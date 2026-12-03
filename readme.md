# Airlines Operations & Revenue Analytics (Snowflake + dbt + Power BI)

An end-to-end modern data engineering and analytics pipeline built on a relational Airlines dataset. This project demonstrates incremental Change Data Capture (CDC) in Snowflake, modular ELT transformations and data quality testing with dbt Core, and executive KPI reporting in Power BI.

## Architecture & Data Flow
1. **Ingestion (`RAW`):** Chunked transactional flight batches (`flights_batch1.csv`, `flights_batch2.csv`) and reference tables (`airports`, `aircrafts`, `ticket_flights`) loaded into `AIRLINE_DB.RAW` via Snowflake internal stage (`AIRLINE_RAW_STAGE`).
2. **Incremental CDC (`PROCESSED`):** Snowflake Streams (`RAW.FLIGHTS_STREAM`) and Tasks (`PROCESSED.MERGE_FLIGHTS_TASK`) capture and `MERGE` incremental flight updates into `PROCESSED.FLIGHTS_CLEAN` (33,121 deduplicated rows).
3. **Transformation & Testing (`ANALYTICS_STAGING` → `ANALYTICS`):** dbt Core parses JSON attributes, calculates departure delays, aggregates ticket revenue, and builds the final `ANALYTICS.FCT_FLIGHTS` mart table validated with `unique`, `not_null`, and `accepted_values` tests (`PASS=8`).
4. **BI Reporting (Power BI):** Connected to Snowflake in Import mode with a dedicated `Key Measures` table tracking **Total Flights**, **Total Revenue**, **OTP %**, and **Avg Delay (Mins)**.

## dbt Lineage Graph
![dbt Lineage Graph](powerbi/dbt_lineage.png)

## Power BI Dashboard
![Airline Operations & Revenue Analytics Dashboard](powerbi/dashboard_overview.png)

## Tech Stack
* **Cloud Data Warehouse:** Snowflake (Stages, Streams, Tasks, SQL)
* **Transformation & Testing:** dbt Core (`dbt-snowflake`), YAML, Jinja
* **BI & Visualization:** Power BI Desktop, DAX
* **Scripting & Version Control:** Python, SQLite, Git, GitHub

## Repository Structure
```text
├── dbt_airline/           # dbt Core project (staging views, fct_flights mart, tests)
├── snowflake_scripts/     # Snowflake DDL, stage loading, Streams & Tasks SQL
├── powerbi/               # airline_dashboard.pbix and project screenshots
├── .gitignore
└── README.md