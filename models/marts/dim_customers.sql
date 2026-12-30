with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

orders_agg as (
    select
        customer_id,
        count(*) as nb_orders,
        countif(status='SUCCESS') as nb_success_orders,
        {{ success_amount('amount', 'status') }} as total_success_amount
    from orders
    group by customer_id
)

select
    c.customer_id,
    c.name,
    c.city,
    coalesce(o.nb_orders, 0) as nb_orders,
    coalesce(o.nb_success_orders, 0) as nb_success_orders,
    coalesce(o.total_success_amount, 0) as total_success_amount
from customers as c
left join orders_agg as o
    on c.customer_id = o.customer_id