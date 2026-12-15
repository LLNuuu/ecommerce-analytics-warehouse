# E-commerce Analytics Warehouse

This warehouse compares payments with item and freight charges for **99,441 orders** from the [Olist Brazilian E-Commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). It preserves canceled orders and flags incomplete records separately.

Python loads the CSV files into DuckDB. Eight dbt models transform the data in either DuckDB or BigQuery. GitHub Actions runs the models and 37 data tests against a small DuckDB fixture.

[Run the four-order example](#quick-start) · [Explore the validation notebook](notebooks/02_finance_mart_validation.ipynb) · [Inspect the reconciliation model](models/marts/order_reconciliation.sql)

## Reconciliation results

| Status           |     Orders |       Share | Interpretation                                    |
| ---------------- | ---------: | ----------: | ------------------------------------------------- |
| `matched`        |     98,089 |      98.64% | Payments equal the item and freight totals.       |
| `difference`     |        576 |       0.58% | All amounts are available, but the totals differ. |
| `missing_amount` |        776 |       0.78% | At least one required amount is missing.          |
| **Total**        | **99,441** | **100.00%** | **All order statuses included**                   |

Payments exceeded charges on 367 orders and fell short on 209. These differences partly offset each other, leaving a net difference of **BRL 2,870.39** versus **BRL 3,271.95** in absolute differences. The underlying causes remain unconfirmed.

Of the 776 incomplete orders, 603 were marked `unavailable` and 164 were marked `canceled`. The [validation notebook](notebooks/02_finance_mart_validation.ipynb) also breaks down exceptions by customer state and purchase month.

## How reconciliation works

An order can have several items and several payment records. Joining two items directly to three payments would produce six rows, repeating each item three times and each payment twice.

The [item model](models/intermediate/int_order_items_total.sql) and [payment model](models/intermediate/int_order_payments_total.sql) first aggregate each source to one row per `order_id`. The [reconciliation model](models/marts/order_reconciliation.sql) then uses two left joins to attach those totals to `stg_orders`.

```sql
payment_amount - item_amount - freight_amount AS reconciliation_difference
```

Each total has its own completeness check. For example, if one item lacks a freight charge, the order's `freight_amount` is `NULL` even when the other charges are known. The item total can still be complete. Missing detail rows also leave the corresponding totals `NULL`, while recorded zeros stay zero.

If any required total is `NULL`, the difference is `NULL` and the order receives `missing_amount`. Otherwise, an exact zero means `matched` and any nonzero value means `difference`.

## Warehouse architecture

![Local DuckDB pipeline from four Olist CSV files to the order reconciliation and customer marts](docs/warehouse_architecture.svg)

Solid arrows show data flow and dbt model dependencies. The dashed arrow shows where the validation notebook joins the two marts on `customer_id` to analyze orders by state.

| Layer                               | DuckDB schema          | Objects  | Grain and purpose                                                                                      |
| ----------------------------------- | ---------------------- | -------- | ------------------------------------------------------------------------------------------------------ |
| [Raw](ingestion/load_raw.py)        | `raw`                  | 4 tables | Preserve the source rows and load all CSV fields as `VARCHAR`.                                         |
| [Staging](models/staging)           | `staging`              | 4 views  | Clean fields and convert types while preserving the grain of each source.                              |
| [Intermediate](models/intermediate) | `staging_intermediate` | 2 views  | Calculate item, freight and payment totals by order.                                                   |
| [Marts](models/marts)               | `staging_marts`        | 2 tables | Publish one row per `order_id` in `order_reconciliation` and one per `customer_id` in `dim_customers`. |

<details>
<summary>View the source entity relationship diagram</summary>

The [profiling notebook](notebooks/01_source_data_profiling.ipynb) explores these logical relationships. The raw tables do not enforce primary or foreign keys.

![Logical relationships between orders, customers, order items and payments](docs/source_erd.svg)

</details>

## Quick start

Run the following commands from the repository root with `uv` and Python 3.14. The [four-order fixture](tests/fixtures/olist) covers all three reconciliation outcomes and requires no Kaggle download or cloud credentials.

```bash
uv sync --locked
test -f profiles.yml || cp profiles.example.yml profiles.yml

uv run python ingestion/load_raw.py \
  --data-dir tests/fixtures/olist \
  --db-path data/warehouse/ci.duckdb

uv run dbt build --profiles-dir . --target ci
```

Expect **8 models built and 37 tests passed** (`PASS=45 WARN=0 ERROR=0`). The fixture produces two matched orders, one difference and one order with a missing amount.

## Run the full dataset locally

After the initial setup, place these four [Olist CSV files](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) in `data/raw/ecommerce/`.

- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_customers_dataset.csv`

```bash
uv run python ingestion/load_raw.py
uv run dbt debug --profiles-dir . --target dev
uv run dbt build --profiles-dir . --target dev
```

The [loader](ingestion/load_raw.py) replaces all four raw tables in `data/warehouse/ecommerce.duckdb` within one transaction. A failed load rolls back all four changes. Full loads run manually. Scheduled and incremental loads are outside the current scope.

To reproduce the status counts and percentages, run this query against `data/warehouse/ecommerce.duckdb` in a DuckDB client.

```sql
SELECT
    reconciliation_status,
    COUNT(*) AS orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct
FROM staging_marts.order_reconciliation
GROUP BY reconciliation_status
ORDER BY CASE reconciliation_status
    WHEN 'matched' THEN 1
    WHEN 'difference' THEN 2
    ELSE 3
END;
```

If DuckDB reports `Could not set lock`, disconnect any other client using the same file. In a notebook, run `con.close()` before retrying the build.

## Data quality and continuous integration

A passing build can still contain payment discrepancies. The tests check that the warehouse preserves orders and amounts, including exceptions.

| Check                     | What would fail                                                                                                                                                                                                                                                           |
| ------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Keys and relationships    | A duplicate or missing required key, a duplicate composite key, or an order whose customer is absent from `dim_customers`.                                                                                                                                                |
| Type conversion           | A non-null source value that fails a configured [conversion test](models/staging/sources.yml).                                                                                                                                                                            |
| Order coverage and status | A [missing order](tests/assert_order_reconciliation_preserves_orders.sql), a null status or a status outside the three allowed values.                                                                                                                                    |
| Amount preservation       | A mart total that differs from the independently recomputed [item and freight](tests/assert_order_item_amounts_preserved.sql) or [payment](tests/assert_order_payment_amount_preserved.sql) total. The tests use `IS DISTINCT FROM` to catch mismatches involving `NULL`. |

The [GitHub Actions workflow](.github/workflows/ci.yml) is configured for pushes and pull requests. It runs the fixture build in a separate DuckDB database. A deliberate duplicate `order_id` caused the uniqueness test to fail. The build passed again after the fixture was restored. The pull request trigger has yet to be verified separately.

## BigQuery validation

The [dbt macros](macros) choose DuckDB's `TRY_CAST` or BigQuery's `SAFE_CAST` for integers, monetary amounts and date-time fields. The models share the same SQL across both targets.

The full DuckDB and BigQuery builds each produced eight models and passed all 37 tests. Aggregate checks matched across both targets for the total order count, the three status counts and the sums of `item_amount`, `freight_amount`, `payment_amount` and `reconciliation_difference`. One BigQuery build took 198 seconds and processed approximately 118.8 MiB.

### Run on BigQuery

The Python loader writes to DuckDB only. To use BigQuery, load the four CSVs separately into a `raw` dataset as `orders`, `order_items`, `order_payments` and `customers`. Preserve the source column names and use `STRING` for raw fields.

Set the project and location in the `bq_dev` section of your local `profiles.yml` to match your BigQuery environment. The [example profile](profiles.example.yml) uses OAuth and the EU location. Configure Application Default Credentials with access to read the source tables, run jobs and create the output datasets and models.

```bash
uv run dbt debug --profiles-dir . --target bq_dev
uv run dbt build --profiles-dir . --target bq_dev
```
