-- One row per order and product
select
    cast(order_id as int64)     as order_id,
    cast(products_id as int64)  as product_id,
    cast(customer_id as int64)  as customer_id,
    cast(date_date as date)     as order_date,
    cast(net_sales as numeric)  as net_sales,
    cast(qty as int64)          as quantity
from {{ source('raw', 'sales') }}