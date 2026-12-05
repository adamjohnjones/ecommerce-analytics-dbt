-- One row per order: renamed and typed, no business logic
select
    cast(orders_id as int64)     as order_id,
    cast(customers_id as int64)  as customer_id,
    cast(date_date as date)      as order_date,
    cast(net_sales as numeric)   as net_sales
from {{ source('raw', 'orders') }}