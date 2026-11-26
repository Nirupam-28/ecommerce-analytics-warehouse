{{ config(materialized='view') }}

SELECT
    seller_id,

    NULLIF(TRIM(seller_zip_code_prefix), '')::INTEGER
        AS seller_zip_code_prefix,

    INITCAP(TRIM(seller_city)) AS seller_city,
    UPPER(TRIM(seller_state)) AS seller_state

FROM raw.sellers
