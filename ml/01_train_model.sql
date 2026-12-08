create or replace model `thc-analytics.thc_dev.daily_sales_forecast_model`
options(
  model_type = 'ARIMA_PLUS',
  time_series_timestamp_col = 'order_date',
  time_series_data_col = 'net_sales',
  horizon = 30
) as
select
  order_date,
  sum(net_sales) as net_sales
from `thc-analytics.thc_dev.fct_orders`
group by order_date