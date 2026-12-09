# E-commerce order analytics (dbt + BigQuery)

A dbt pipeline that turns order and order-line extracts into tested tables, including customer order segmentation, with a LookML semantic layer, a dashboard and a sales forecast.

**Dashboard:** [E-commerce Daily Performance (Data Studio)](https://datastudio.google.com/reporting/6faf3781-ea5c-4776-ba2e-96aa96b35412/page/cV2EG) (access is restricted to reviewers)

## Structure

| Layer | Models | Purpose |
|---|---|---|
| Staging (views) | `stg_raw__orders`, `stg_raw__sales` | Rename and type raw columns |
| Intermediate (views) | `int_orders__product_quantity`, `int_orders__segmentation` | Quantity per order; segment per order |
| Marts (tables) | `fct_orders`, `fct_orders_segmented`, `fct_orders_enriched` | 2025-2026 orders; 2026 orders with segment; 2025-2026 orders with segment for the dashboard |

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
- One sales order has no matching order. I kept the test but set it to warn, so the pipeline runs while the issue stays visible, and in production I'd raise it with the source owner.

## LookML semantic layer

Files are in `lookml/`: two views (`orders`, `order_segments`) and one model with an `orders` explore.

- Segmentation is defined in LookML as a `case` dimension on the prior-order count, so users can filter and pivot any measure by New, Returning and VIP.
- Descriptions on every field, hidden raw columns and labelled measures guide natural-language (AI) querying.
- A default date filter on the explore limits data scanned.
- The VIP threshold (4) is defined in both dbt and LookML; changing it means updating both.
- No Looker instance was available, so the LookML has not been validated in Looker.

## Forecast

`ml/` holds BigQuery ML SQL, run manually outside dbt:

1. `01_train_model.sql` trains an ARIMA_PLUS model on daily net sales.
2. `02_forecast_table.sql` writes actuals plus a 30-day forecast (80% interval, lower bound clipped at 0) to `daily_sales_forecast`, which the dashboard charts.

With about 17 months of history, yearly seasonality is not reliable; treat the forecast as indicative.

## How I worked

I built this with the help of Claude, which guided me through tools I hadn't used before: dbt, BigQuery and LookML. I ran every step myself, checked the results against the source data (for example, segment counts add up to the 2,573 orders in 2026), and I can walk through each decision in our review.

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
