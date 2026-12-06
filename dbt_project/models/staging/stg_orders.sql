with source as (
    select * from {{ source('staging', 'orders') }}
)

select
    order_id,
    customer_id,
    shipping_address_id,
    order_date,
    case lower(trim(status))
        when 'complete' then 'completed'
        else lower(trim(status))
    end                                          as status,
    total_amount,
    created_at,
    updated_at,
    _airbyte_extracted_at                        as loaded_at
from source