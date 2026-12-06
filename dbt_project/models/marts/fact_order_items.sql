{{ config(
    materialized='incremental',
    unique_key='order_item_id',
    incremental_strategy='delete+insert'
) }}

with items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select customer_id, canonical_customer_id from {{ ref('stg_customers') }}
),

joined as (
    select
        i.order_item_id,
        i.order_id,
        i.product_id,
        c.canonical_customer_id,
        o.order_date,
        o.status as order_status,
        i.quantity,
        i.unit_price,
        i.discount_pct,
        greatest(i.updated_at, o.updated_at) as updated_at
    from items i
    join orders o on o.order_id = i.order_id
    left join customers c on c.customer_id = o.customer_id
)

select
    {{ dbt_utils.generate_surrogate_key(['order_item_id']) }}              as order_item_key,
    order_item_id,
    order_id,
    {{ dbt_utils.generate_surrogate_key(['canonical_customer_id']) }}      as customer_key,
    {{ dbt_utils.generate_surrogate_key(['product_id']) }}                 as product_key,
    to_char(order_date at time zone 'UTC', 'YYYYMMDD')::int               as order_date_key,
    order_date,
    order_status,
    quantity,
    unit_price,
    discount_pct,
    quantity * unit_price                                                  as gross_amount,
    round(quantity * unit_price * (discount_pct / 100.0), 2)              as discount_amount,
    round(quantity * unit_price * (1 - discount_pct / 100.0), 2)          as net_amount,
    updated_at
from joined

{% if is_incremental() %}
where updated_at > (select max(updated_at) from {{ this }})
{% endif %}