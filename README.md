# E-commerce Analytics Warehouse

## Overview

The project compares order-level payments with item and freight totals to identify reconciliation differences.

It uses four CSV files--orders, order_items, order_payments and customers--from [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

Python loads the CSV files into DuckDB, and dbt cleans and transforms the data. Item and payment records are aggregated separately to the order level before being left joined to orders.

The final table contains one row per order and assigns each row one of 3 reconciliation statuses: `matched`, `difference`, or `missing_amount`.

## Data Architecture

| Layer        | DuckDB Schema          | Materialization | Purpose                                                           |
| ------------ | ---------------------- | --------------- | ----------------------------------------------------------------- |
| Raw          | `raw`                  | table           | load csv into DuckDB                                              |
| Staging      | `staging`              | view            | clean fields and convert data types while preserving source grain |
| Intermediate | `staging_intermediate` | view            | aggregate item and payment records separately to the  order level |
| Marts        | `staging_marts`        | table           | the final product for reconciliation                              |

![Warehouse architecture](docs/warehouse_architecture.svg)


## Source Data Model

![Source ER diagram](docs/source_erd.svg)

The diagram shows logical keys and relationships identified during EDA.

All Raw columns are stored as VARCHAR.

The keys and relationships shown in the diagram are not enforced as database constraints.

## Setup and Run
Prerequisites:
* Run from the project directory
* The project is a uv project
* requires python ≥ 3.14

**Step1: Install dependencies**
```
uv sync --locked
```

**Step2: prepare the source files**

download files from [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) 

place the following files into `data/raw/ecommerce/`
* olist_customers_dataset.csv
* olist_order_items_dataset.csv
* olist_orders_dataset.csv
* olist_order_payments_dataset.csv

**Step3: prepre the dbt profile**

```
cp profiles.example.yml profiles.yml
```

**Step4: load data**

```
uv run python ingestion/load_raw.py
```

**Step5: Check connection and rebuild**

```
uv run dbt debug --profiles-dir .
uv run dbt build --profiles-dir .
```

## Troubleshooting

`Could not set lock`
Other processes(e.g. DBeaver, notebook) might hold the same lock.
Close the connections in other processes and rerun the command.
Run `con.close()` in notbeook to close the connection.


## Validation Results

| reconciliation_status | order counts |
| --------------------- | ------------ |
| matched               | 98,089       |
| difference            | 576          |
| missing_amount        | 776          |
| Total                 | 99,441       |

Source [notebook](notebooks/02_finance_mart_validation.ipynb)

## Data Quality

**Key Checks**
Model keys are tested for non-null values and uniqueness, including composite keys.

**Type Conversion Checks**
Tests identify non-null source values that cannot be converted to `BIGINT`, `DECIMAL(18,2)`, `TIMESTAMP`

**Relationship Checks**
Each non-null `customer_id` in `order_reconciliation` must exist in `stg_customers`

**Status Checks**
`reconciliation_status` cannot be null and can contain only `matched`, `difference`, `missing_amount`

**Order Completeness**
Every `order_id` in `stg_orders` must be present in `staging_marts.order_reconciliation`

These rules are validated through dbt tests. The database does not enforce primary key or foreign key constraints.

## Known Limitations

* The cause for differences in 576 orders remains undetermined. 
* 776 orders have null-values in the required amounts.
* Current Version only supports manual load. It hasn't implemented incremental loading and automatic scheduling.
