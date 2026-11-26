{{ config(materialized='view') }}

SELECT
    order_id,
    NULLIF(TRIM(order_item_id), '')::INTEGER AS order_item_id,
    product_id,
    seller_id,

    NULLIF(TRIM(shipping_limit_date), '')::TIMESTAMP
        AS shipping_limit_date,

    NULLIF(TRIM(price), '')::NUMERIC(12,2) AS price,
    NULLIF(TRIM(freight_value), '')::NUMERIC(12,2)
        AS freight_value

FROM raw.order_items
