{{ config(materialized='view') }}

WITH customer_orders AS (

    SELECT
        customer_id,
        order_id,
        order_status,
        order_purchase_timestamp

    FROM {{ ref('stg_orders') }}

),

customer_revenue AS (

    SELECT
        customer_id,
        order_id,
        SUM(total_item_value) AS order_value

    FROM {{ ref('int_order_items_enriched') }}

    GROUP BY
        customer_id,
        order_id

)

SELECT
    co.customer_id,

    COUNT(DISTINCT co.order_id) AS total_orders,

    COUNT(DISTINCT CASE
        WHEN co.order_status = 'delivered'
        THEN co.order_id
    END) AS delivered_orders,

    MIN(co.order_purchase_timestamp) AS first_order_date,

    MAX(co.order_purchase_timestamp) AS most_recent_order_date,

    COALESCE(SUM(cr.order_value), 0) AS total_spent,

    COALESCE(AVG(cr.order_value), 0) AS average_order_value

FROM customer_orders co

LEFT JOIN customer_revenue cr
    ON co.customer_id = cr.customer_id
    AND co.order_id = cr.order_id

GROUP BY co.customer_id
