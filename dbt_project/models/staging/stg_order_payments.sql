{{ config(materialized='view') }}

SELECT
    order_id,

    NULLIF(TRIM(payment_sequential), '')::INTEGER
        AS payment_sequential,

    LOWER(TRIM(payment_type)) AS payment_type,

    NULLIF(TRIM(payment_installments), '')::INTEGER
        AS payment_installments,

    NULLIF(TRIM(payment_value), '')::NUMERIC(12,2)
        AS payment_value

FROM raw.order_payments
