with customers as (
    select * from {{ ref('stg_customers') }}
),

canonical as (
    select * from customers
    where customer_id = canonical_customer_id
),

address_pick as (
    select distinct on (c.canonical_customer_id)
        c.canonical_customer_id,
        a.city,
        a.state
    from customers c
    join {{ ref('stg_addresses') }} a on a.customer_id = c.customer_id
    order by c.canonical_customer_id, a.is_default desc, a.updated_at desc
)

select
    {{ dbt_utils.generate_surrogate_key(['c.customer_id']) }} as customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    c.signup_date,
    c.is_active,
    a.city,
    a.state,
    r.region
from canonical c
left join address_pick a on a.canonical_customer_id = c.customer_id
left join {{ ref('state_region') }} r on r.state = a.state