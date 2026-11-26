{{ config(materialized='table') }}

SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_zip_code_prefix,
    c.customer_city,
    c.customer_state,

    COALESCE(h.total_orders, 0) AS total_orders,
    COALESCE(h.delivered_orders, 0) AS delivered_orders,

    h.first_order_date,
    h.most_recent_order_date,

    COALESCE(h.total_spent, 0) AS total_spent,
    COALESCE(h.average_order_value, 0) AS average_order_value

FROM {{ ref('stg_customers') }} c

LEFT JOIN {{ ref('int_customer_order_history') }} h
    ON c.customer_id = h.customer_id
