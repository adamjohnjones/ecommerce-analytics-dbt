create or replace table `thc-analytics.thc_dev.daily_sales_forecast` as

select
  order_date as sales_date,
  sum(net_sales) as actual_net_sales,
  cast(null as float64) as forecast_net_sales,
  cast(null as float64) as forecast_lower_bound,
  cast(null as float64) as forecast_upper_bound
from `thc-analytics.thc_dev.fct_orders`
group by order_date

union all

select
  date(forecast_timestamp),
  null,
  forecast_value,
  greatest(prediction_interval_lower_bound, 0),
  prediction_interval_upper_bound
from ml.forecast(
  model `thc-analytics.thc_dev.daily_sales_forecast_model`,
  struct(30 as horizon, 0.8 as confidence_level)
)