# Telco Customer Analysis (Oracle SQL)

[![SQL tests](https://github.com/onuralpsb/telco-project/actions/workflows/sql-tests.yml/badge.svg)](https://github.com/onuralpsb/telco-project/actions/workflows/sql-tests.yml)

A small telecom database and 11 SQL queries that answer business questions about its customers: who is on which tariff, who is close to their data limit, whose monthly record is missing, and who has not paid.

**Stack:** Oracle Database 21c XE, SQL, Docker Compose, GitHub Actions

## Data model

```mermaid
erDiagram
    TARIFFS ||--o{ CUSTOMERS : "is used by"
    CUSTOMERS ||--o| MONTHLY_STATS : "has"

    TARIFFS {
        number TARIFF_ID PK
        varchar NAME
        number MONTHLY_FEE
        number DATA_LIMIT
        number MINUTE_LIMIT
        number SMS_LIMIT
    }
    CUSTOMERS {
        number CUSTOMER_ID PK
        varchar NAME
        varchar CITY
        date SIGNUP_DATE
        number TARIFF_ID FK
    }
    MONTHLY_STATS {
        number ID PK
        number CUSTOMER_ID FK
        number DATA_USAGE
        number MINUTE_USAGE
        number SMS_USAGE
        varchar PAYMENT_STATUS
    }
```

The sample data has 5 tariffs, 250 customers and 238 monthly records. All customers are fictional. 12 customers have no monthly record on purpose, so that the missing-data queries have something to find.

## Run it

You need [Docker](https://docs.docker.com/get-docker/).

```bash
git clone https://github.com/onuralpsb/telco-project.git
cd telco-project
cp .env.example .env            # then set your own passwords
docker compose up -d --wait     # the first start takes a few minutes
./scripts/run_sql.sh queries/telco_analysis.sql
```

The schema and sample data load automatically on the first start. To use a SQL client instead, connect to `localhost:1521`, service `XEPDB1`, with the user and password from `.env`.

To start again from an empty database, run `docker compose down -v`. This deletes the database volume.

## Questions and answers

| # | Question | Result on the sample data | SQL used |
|---|---|---|---|
| 1.1 | Who is on the *Kobiye Destek* tariff? | 30 customers | `JOIN` |
| 1.2 | Who joined it most recently? | Tuna Kurt, 29 Nov 2025 | `FETCH FIRST ... WITH TIES` |
| 2.1 | How are customers spread across tariffs? | *Standart* leads with 78 | `LEFT JOIN`, `GROUP BY` |
| 3.1 | Who signed up first? | 6 customers on 4 Jan 2021 | Subquery |
| 3.2 | Which cities are they from? | 5 cities, Bursa has 2 | Common table expression |
| 4.1 | Whose monthly record is missing? | 12 customers | Anti-join |
| 4.2 | Which cities are they from? | Istanbul has the most, 4 | Anti-join, `GROUP BY` |
| 5.1 | Who used at least 75% of their data? | 29 customers | Three-table `JOIN` |
| 5.2 | Who used up every limit? | 9 customers | Three-table `JOIN` |
| 6.1 | Who has an unpaid bill? | 42 customers | `JOIN` |
| 6.2 | How do payments differ by tariff? | 10 tariff and status pairs | Two-level `GROUP BY` |

All queries are in [`queries/telco_analysis.sql`](queries/telco_analysis.sql).

## Tests

Every push starts a real Oracle database in GitHub Actions, loads the data, runs all the queries and compares the key results with known answers. To run the checks yourself:

```bash
./scripts/run_sql.sh tests/check_results.sql
```

## Project structure

```text
sql/        Schema and sample data, loaded in numeric order
queries/    The 11 analysis queries
tests/      Result checks
scripts/    Sample data generator and SQL runner
docker/     Database start-up script
```
