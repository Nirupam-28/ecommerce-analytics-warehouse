{{ config(materialized='table') }}

SELECT
    c.customer_state,

    COUNT(*) AS total_orders,

    COUNT(*) FILTER (
        WHERE o.order_delivered_customer_date IS NOT NULL
    ) AS delivered_orders,

    COUNT(*) FILTER (
        WHERE o.delivered_on_time = TRUE
    ) AS on_time_orders,

    COUNT(*) FILTER (
        WHERE o.delivered_on_time = FALSE
          AND o.order_delivered_customer_date IS NOT NULL
    ) AS delayed_orders,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE o.delivered_on_time = TRUE
        ) /
        NULLIF(
            COUNT(*) FILTER (
                WHERE o.order_delivered_customer_date IS NOT NULL
            ),
            0
        ),
        2
    ) AS on_time_delivery_percentage,

    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date -
                    o.order_purchase_timestamp
                )
            ) / 86400.0
        ) FILTER (
            WHERE o.order_delivered_customer_date IS NOT NULL
        ),
        2
    ) AS average_delivery_days

FROM {{ ref('fct_orders') }} o

LEFT JOIN {{ ref('dim_customers') }} c
    ON o.customer_id = c.customer_id

GROUP BY c.customer_state
