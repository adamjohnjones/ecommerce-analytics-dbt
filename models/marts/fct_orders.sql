{{
    config(
        partition_by={'field': 'order_date', 'data_type': 'date', 'granularity': 'month'},
        cluster_by=['customer_id']
    )
}}

select
    orders.order_id,
    orders.customer_id,
    orders.order_date,
    orders.net_sales,
    quantities.qty_product
from {{ ref('stg_raw__orders') }} as orders
left join {{ ref('int_orders__product_quantity') }} as quantities
    on orders.order_id = quantities.order_id
where {{ filter_years('orders.order_date', var('report_start_year'), var('report_end_year')) }}