# E-commerce order analytics (dbt + BigQuery)

A dbt pipeline that turns order and order-line extracts into tested tables, including customer order segmentation.

## Structure

| Layer | Models | Purpose |
|---|---|---|
| Staging (views) | `stg_raw__orders`, `stg_raw__sales` | Rename and type raw columns |
| Intermediate (views) | `int_orders__product_quantity`, `int_orders__segmentation` | Quantity per order; segment per order |
| Marts (tables) | `fct_orders`, `fct_orders_segmented` | 2025-2026 orders; 2026 orders with segment |

## Design choices

- Marts are partitioned by month and clustered to limit data scanned.
- Years and segment thresholds are variables; the date filter is a macro.
- Segmentation uses all order history, then filters to 2026.
- Tests cover uniqueness, nulls, relationships, accepted values and first order = New.

## Results

Exercise queries are in `analyses/`. Exercise 4 is `fct_orders`; exercise 6 is `fct_orders_segmented`.

- Orders in 2026: 2,573
- Segments: New 1,079, Returning 799, VIP 695

## Assumptions and data notes

- "Number of products" means total units, not distinct products.
- Segments count a customer's orders in the previous 12 months; same-day orders are ranked by order ID.
- The data starts on 2025-07-09, so orders before 2026-07-09 have less than 12 months of history.
- The brief's stated date range (2022-2023) differs from the data (2025-2026).
- One order appears in sales but not in orders; its test is set to warn.

## How to run

Requires Python 3.11, the Google Cloud CLI and a BigQuery project. The project ID is set in `profiles.yml` and `load_raw.py`. Data files are not included; place them in `data/THCAnalyticsInsights/`.

```powershell
py -3.11 -m venv .venv
.\.venv\Scripts\python.exe -m pip install dbt-core dbt-bigquery openpyxl
gcloud.cmd auth application-default login
.\.venv\Scripts\python.exe load_raw.py
.\.venv\Scripts\dbt.exe deps
.\.venv\Scripts\dbt.exe build
```

## Possible improvements

- Incremental models for much larger data volumes.