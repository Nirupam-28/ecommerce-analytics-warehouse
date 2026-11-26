{{ config(materialized='table') }}

WITH seller_metrics AS (

    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(*) AS total_items_sold,
        SUM(price) AS total_sales,
        SUM(freight_value) AS total_freight

    FROM {{ ref('int_order_items_enriched') }}

    GROUP BY seller_id

)

SELECT
    s.seller_id,
    s.seller_zip_code_prefix,
    s.seller_city,
    s.seller_state,

    COALESCE(sm.total_orders, 0) AS total_orders,
    COALESCE(sm.total_items_sold, 0) AS total_items_sold,
    COALESCE(sm.total_sales, 0) AS total_sales,
    COALESCE(sm.total_freight, 0) AS total_freight

FROM {{ ref('stg_sellers') }} s

LEFT JOIN seller_metrics sm
    ON s.seller_id = sm.seller_id
