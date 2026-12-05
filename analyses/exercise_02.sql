select
    date_trunc(order_date, month) as order_month,
    count(*) as number_of_orders
from {{ ref('fct_orders') }}
where {{ filter_years('order_date', var('analysis_year'), var('analysis_year')) }}
group by order_month
order by order_month