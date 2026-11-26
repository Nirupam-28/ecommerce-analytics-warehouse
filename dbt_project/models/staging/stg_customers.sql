{{ config(materialized='view') }}

WITH source AS (

    SELECT *
    FROM raw.customers

),

renamed AS (

    SELECT
        customer_id,
        customer_unique_id,

        NULLIF(TRIM(customer_zip_code_prefix), '')::INTEGER
            AS customer_zip_code_prefix,

        INITCAP(TRIM(customer_city))
            AS customer_city,

        UPPER(TRIM(customer_state))
            AS customer_state

    FROM source

),

deduplicated AS (

    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY customer_id
        ) AS row_num

    FROM renamed

)

SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state

FROM deduplicated
WHERE row_num = 1
