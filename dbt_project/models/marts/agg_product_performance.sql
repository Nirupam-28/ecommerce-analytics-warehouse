{{ config(materialized='table') }}

WITH product_metrics AS (

    SELECT
        product_id,
        product_category_name,
        COUNT(*) AS total_items_sold,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(price) AS total_revenue,
        AVG(price) AS average_selling_price

    FROM {{ ref('fct_order_items') }}

    GROUP BY
        product_id,
        product_category_name

),

ranked_products AS (

    SELECT
        *,

        RANK() OVER (
            PARTITION BY product_category_name
            ORDER BY total_revenue DESC
        ) AS category_revenue_rank

    FROM product_metrics

)

SELECT
    p.product_id,
    p.product_category_english,
    rp.total_items_sold,
    rp.total_orders,
    rp.total_revenue,
    rp.average_selling_price,
    rp.category_revenue_rank

FROM ranked_products rp

LEFT JOIN {{ ref('dim_products') }} p
    ON rp.product_id = p.product_id
