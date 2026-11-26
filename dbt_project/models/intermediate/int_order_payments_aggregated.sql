{{ config(materialized='view') }}

SELECT
    order_id,

    COUNT(*) AS payment_count,

    SUM(payment_value) AS total_payment_value,

    SUM(payment_installments) AS total_installments,

    STRING_AGG(
        DISTINCT payment_type,
        ', ' ORDER BY payment_type
    ) AS payment_types

FROM {{ ref('stg_order_payments') }}

GROUP BY order_id
