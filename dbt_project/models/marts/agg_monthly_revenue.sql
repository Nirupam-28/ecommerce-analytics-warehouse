{{ config(materialized='table') }}

SELECT
    DATE_TRUNC(
        'month',
        order_purchase_timestamp
    )::DATE AS order_month,

    COUNT(*) AS total_orders,

    COUNT(DISTINCT customer_id) AS unique_customers,

    SUM(product_revenue) AS product_revenue,

    SUM(freight_revenue) AS freight_revenue,

    SUM(total_order_value) AS total_revenue,

    AVG(total_order_value) AS average_order_value

FROM {{ ref('fct_orders') }}

WHERE order_purchase_timestamp IS NOT NULL

GROUP BY 1
