view: order_segments {
  sql_table_name: `thc-analytics.thc_dev.int_orders__segmentation` ;;

  dimension: order_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.order_id ;;
  }

  dimension: prior_orders_12m {
    type: number
    label: "Orders in Previous 12 Months"
    sql: ${TABLE}.prior_orders_12m ;;
    description: "Number of orders the same customer placed in the 12 months before this order."
  }

  dimension: customer_segment {
    description: "Segment of the customer at the time of this order. New: no orders in the previous 12 months. Returning: 1 to 3. VIP: 4 or more. A customer can change segment over time."
    case: {
      when: {
        label: "New"
        sql: ${prior_orders_12m} = 0 ;;
      }
      when: {
        label: "Returning"
        sql: ${prior_orders_12m} < 4 ;;
      }
      when: {
        label: "VIP"
        sql: ${prior_orders_12m} >= 4 ;;
      }
    }
  }
}