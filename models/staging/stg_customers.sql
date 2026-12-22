{{ config(materialized='table') }}

WITH source_customers AS (

    SELECT
        customer_id,
        name,
        city,
        updated_at
    FROM {{ source('raw', 'customers') }}

),

deduplicated_customers AS (

    SELECT *
    FROM source_customers
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY updated_at DESC
    ) = 1

)

SELECT *
FROM deduplicated_customers