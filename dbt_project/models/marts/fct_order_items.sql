{{ config(materialized='table') }}

SELECT
    order_id,
    order_item_id,
    product_id,
    product_category_name,
    seller_id,
    seller_city,
    seller_state,
    customer_id,

    order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    shipping_limit_date,

    price,
    freight_value,
    total_item_value,

    CASE
        WHEN order_delivered_customer_date IS NOT NULL
         AND order_estimated_delivery_date IS NOT NULL
         AND order_delivered_customer_date
             <= order_estimated_delivery_date
        THEN TRUE
        ELSE FALSE
    END AS delivered_on_time

FROM {{ ref('int_order_items_enriched') }}
