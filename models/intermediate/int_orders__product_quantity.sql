-- One row per order: total units across its products
select
    order_id,
    sum(quantity) as qty_product
from {{ ref('stg_raw__sales') }}
group by order_id