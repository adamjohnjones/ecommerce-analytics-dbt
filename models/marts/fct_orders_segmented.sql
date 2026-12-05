{{
    config(
        partition_by={'field': 'order_date', 'data_type': 'date', 'granularity': 'month'},
        cluster_by=['order_segmentation', 'customer_id']
    )
}}

select
    orders.order_id,
    orders.customer_id,
    orders.order_date,
    orders.net_sales,
    orders.qty_product,
    segments.order_segmentation
from {{ ref('fct_orders') }} as orders
left join {{ ref('int_orders__segmentation') }} as segments
    on orders.order_id = segments.order_id
where {{ filter_years('orders.order_date', var('analysis_year'), var('analysis_year')) }}