# Replace with the BigQuery connection name set up in your Looker instance
connection: "bigquery_connection"

include: "/lookml/views/*.view.lkml"

explore: orders {
  label: "Orders"
  description: "E-commerce orders from 2025 and 2026, one row per order, with the customer segment at the time of each order. Use for questions about sales, order volume, basket size and customer segments."

  # Applies a date filter by default so BigQuery scans less data
  conditionally_filter: {
    filters: [orders.order_date: "2 years"]
    unless: [orders.order_id, orders.customer_id]
  }

  join: order_segments {
    view_label: "Customer Segment"
    type: left_outer
    relationship: one_to_one
    sql_on: ${orders.order_id} = ${order_segments.order_id} ;;
  }
}