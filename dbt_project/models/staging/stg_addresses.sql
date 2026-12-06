select
    address_id,
    customer_id,
    lower(trim(address_type))        as address_type,
    nullif(trim(address_line), '')   as address_line,
    initcap(trim(city))              as city,
    initcap(trim(state))             as state,
    trim(country)                    as country,
    nullif(trim(postal_code), '')    as postal_code,
    coalesce(is_default, false)      as is_default,
    created_at,
    updated_at,
    _airbyte_extracted_at            as loaded_at
from {{ source('staging', 'addresses') }}