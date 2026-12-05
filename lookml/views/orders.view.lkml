view: orders {
  sql_table_name: `thc-analytics.thc_dev.fct_orders` ;;

  # Dimensions: things to group and filter by
  dimension: order_id {
    primary_key: yes
    type: number
    value_format_name: id
    description: "Unique identifier of an order. One row per order."
  }

  dimension: customer_id {
    type: number
    value_format_name: id
    description: "Unique identifier of the customer who placed the order."
  }

  dimension_group: order {
    type: time
    timeframes: [date, week, month, quarter, year]
    datatype: date
    convert_tz: no
    sql: ${TABLE}.order_date ;;
    description: "Date the order was placed."
  }

  # Raw columns are hidden so users and AI use the measures instead
  dimension: net_sales {
    hidden: yes
    type: number
    sql: ${TABLE}.net_sales ;;
  }

  dimension: qty_product {
    hidden: yes
    type: number
    sql: ${TABLE}.qty_product ;;
  }

  # Measures: calculations
  measure: order_count {
    type: count
    label: "Number of Orders"
    description: "Count of orders."
    drill_fields: [order_details*]
  }

  measure: customer_count {
    type: count_distinct
    sql: ${customer_id} ;;
    label: "Number of Customers"
    description: "Count of unique customers who ordered."
  }

  measure: total_net_sales {
    type: sum
    sql: ${net_sales} ;;
    value_format_name: decimal_2
    label: "Net Sales"
    description: "Total net revenue. Use for questions about sales or revenue."
    drill_fields: [order_details*]
  }

  measure: average_order_value {
    type: number
    sql: safe_divide(${total_net_sales}, ${order_count}) ;;
    value_format_name: decimal_2
    label: "Average Order Value"
    description: "Net sales divided by number of orders."
  }

  measure: average_units_per_order {
    type: average
    sql: ${qty_product} ;;
    value_format_name: decimal_2
    label: "Average Units per Order"
    description: "Average total units in an order, not distinct products."
  }

  set: order_details {
    fields: [order_id, customer_id, order_date, total_net_sales]
  }
}