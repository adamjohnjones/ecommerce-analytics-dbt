-- A customer's first ever order must be segmented as New
select customer_id
from {{ ref('int_orders__segmentation') }}
qualify row_number() over (partition by customer_id order by order_date, order_id) = 1
    and order_segmentation != 'New'