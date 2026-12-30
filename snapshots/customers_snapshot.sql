{% snapshot customers_snapshot %}

{{
    config(
        target_schema='ecommerce_dev',
        unique_key='customer_id',
        strategy='timestamp',
        updated_at='updated_at'
    )
}}

select * from {{ ref('stg_customers') }}

{% endsnapshot %}