{{ config(materialized='view') }}

SELECT
    NULLIF(TRIM(geolocation_zip_code_prefix), '')::INTEGER
        AS geolocation_zip_code_prefix,

    NULLIF(TRIM(geolocation_lat), '')::NUMERIC(10,7)
        AS geolocation_lat,

    NULLIF(TRIM(geolocation_lng), '')::NUMERIC(10,7)
        AS geolocation_lng,

    INITCAP(TRIM(geolocation_city)) AS geolocation_city,
    UPPER(TRIM(geolocation_state)) AS geolocation_state

FROM raw.geolocation
