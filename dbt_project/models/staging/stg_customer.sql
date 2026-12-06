with source as (
    select * from {{ source('staging', 'customers') }}
),

cleaned as (
    select
        customer_id,
        initcap(trim(first_name))      as first_name,
        initcap(trim(last_name))       as last_name,
        nullif(lower(trim(email)), '') as email,
        nullif(trim(phone), '')        as phone,
        signup_date,
        coalesce(is_active, false)     as is_active,
        created_at,
        updated_at,
        _airbyte_extracted_at          as loaded_at
    from source
)

select
    *,
    case
        when email is null then customer_id
        else min(customer_id) over (partition by email)
    end as canonical_customer_id
from cleaned