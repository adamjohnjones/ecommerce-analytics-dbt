select count(*) as number_of_orders
from {{ ref('fct_orders') }}
where {{ filter_years('order_date', var('analysis_year'), var('analysis_year')) }}