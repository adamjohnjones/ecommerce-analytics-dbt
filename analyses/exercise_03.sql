select
    date_trunc(order_date, month) as order_month,
    round(avg(qty_product), 2) as avg_products_per_order
from {{ ref('fct_orders') }}
where {{ filter_years('order_date', var('analysis_year'), var('analysis_year')) }}
group by order_month
order by order_month