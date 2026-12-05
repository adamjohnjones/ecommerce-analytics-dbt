-- One row per order, using ALL history so the lookback is as complete as possible
with orders as (
    select order_id, customer_id, order_date
    from {{ ref('stg_raw__orders') }}
),

prior_order_counts as (
    select
        orders.order_id,
        orders.customer_id,
        orders.order_date,
        count(previous.order_id) as prior_orders_12m
    from orders
    left join orders as previous
        on orders.customer_id = previous.customer_id
        and previous.order_date >= date_sub(orders.order_date, interval {{ var('segment_lookback_months') }} month)
        -- earlier day, or same day with a lower order id
        and (
            previous.order_date < orders.order_date
            or (previous.order_date = orders.order_date and previous.order_id < orders.order_id)
        )
    group by orders.order_id, orders.customer_id, orders.order_date
)

select
    order_id,
    customer_id,
    order_date,
    prior_orders_12m,
    case
        when prior_orders_12m = 0 then 'New'
        when prior_orders_12m < {{ var('vip_min_prior_orders') }} then 'Returning'
        else 'VIP'
    end as order_segmentation
from prior_order_counts