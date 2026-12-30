{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='order_id',
    partition_by={
        'field': 'updated_at',
        'data_type': 'timestamp',
        'granularity': 'day'
    },
    cluster_by=['customer_id']
) }}

WITH source_orders AS (

    SELECT
        order_id,
        customer_id,
        amount,
        status,
        updated_at,
        _ingested_at
    FROM {{ source('raw', 'orders') }}

    {% if is_incremental() %}
    WHERE updated_at >= TIMESTAMP_SUB(
        (SELECT MAX(updated_at) FROM {{ this }}), INTERVAL 3 DAY
    )
    {% endif %}

),

deduplicated_orders AS (

    SELECT *
    FROM source_orders
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY order_id
        ORDER BY updated_at DESC, _ingested_at DESC
    ) = 1

)

SELECT *
FROM deduplicated_orders