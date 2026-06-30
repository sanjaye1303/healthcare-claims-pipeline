# Healthcare Claims Data Quality & Analytics Pipeline

A personal project simulating a healthcare claims processing system in PostgreSQL, focused on data quality detection, relational schema design, and SQL-based analytics.

## Problem
Healthcare claims data is prone to quality issues — invalid amounts, claims for ineligible members, future-dated entries, and duplicates. This project builds a pipeline to generate realistic claims data, detect these issues automatically, and surface business insights from the cleaned data.

## Tech Stack
- PostgreSQL (schema design, PL/pgSQL functions, analytical SQL)
- Python (Faker, psycopg2) for synthetic data generation

## Project Structure
- `schema/` — table definitions for providers, members, claims, claim status history
- `data-generation/` — Python script generating ~10,000 realistic synthetic records
- `data-quality-checks/` — SQL queries and a PL/pgSQL function to detect and flag bad data
- `analytics-queries/` — SQL analytics using window functions and CTEs

## Key Results
- Generated 200 providers, 2,000 members, 8,000 claims, 3,000 status history records
- Automated flagging function identified 1,862 claims (~23%) with data quality issues (invalid amounts, future dates, inactive member claims)
- Built analytics including monthly claims trends, top providers by volume, and rejection rate by specialty

## How to Run
1. Run `schema/create_tables.sql` to create the database schema
2. Run `data-generation/generate_data.py` (update DB password first) to populate sample data
3. Run `data-quality-checks/flag_bad_claims.sql` to create the flagging function, then call `SELECT flag_bad_claims();`
4. Run queries in `data-quality-checks/quality_check_queries.sql` and `analytics-queries/claims_analytics.sql` to explore results

## Possible Next Steps
- Automate the pipeline with a scheduler (e.g., cron or Airflow)
- Add lineage tracking and a data dictionary
- Convert key queries into materialized views for performance at scale
