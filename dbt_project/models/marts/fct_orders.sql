{{ config(materialized='table') }}

WITH item_metrics AS (

    SELECT
        order_id,
        COUNT(*) AS total_items,
        COUNT(DISTINCT product_id) AS unique_products,
        COUNT(DISTINCT seller_id) AS unique_sellers,
        SUM(price) AS product_revenue,
        SUM(freight_value) AS freight_revenue,
        SUM(total_item_value) AS total_order_value

    FROM {{ ref('int_order_items_enriched') }}

    GROUP BY order_id

),

orders AS (

    SELECT *
    FROM {{ ref('stg_orders') }}

),

payments AS (

    SELECT *
    FROM {{ ref('int_order_payments_aggregated') }}

)

SELECT
    o.order_id,
    o.customer_id,

    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,

    COALESCE(i.total_items, 0) AS total_items,
    COALESCE(i.unique_products, 0) AS unique_products,
    COALESCE(i.unique_sellers, 0) AS unique_sellers,

    COALESCE(i.product_revenue, 0) AS product_revenue,
    COALESCE(i.freight_revenue, 0) AS freight_revenue,
    COALESCE(i.total_order_value, 0) AS total_order_value,

    COALESCE(p.payment_count, 0) AS payment_count,
    COALESCE(p.total_payment_value, 0) AS total_payment_value,
    COALESCE(p.total_installments, 0) AS total_installments,
    p.payment_types,

    CASE
        WHEN o.order_delivered_customer_date IS NOT NULL
         AND o.order_estimated_delivery_date IS NOT NULL
         AND o.order_delivered_customer_date
             <= o.order_estimated_delivery_date
        THEN TRUE
        ELSE FALSE
    END AS delivered_on_time

FROM orders o

LEFT JOIN item_metrics i
    ON o.order_id = i.order_id

LEFT JOIN payments p
    ON o.order_id = p.order_id
