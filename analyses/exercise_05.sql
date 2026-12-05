select order_id, order_date, prior_orders_12m, order_segmentation
from {{ ref('int_orders__segmentation') }}
where {{ filter_years('order_date', var('analysis_year'), var('analysis_year')) }}
order by order_date, order_id