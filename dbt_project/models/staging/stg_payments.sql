
select
    payment_id,
    order_id,
    amount,
    lower(trim(payment_method))       as payment_method,
    lower(trim(payment_status))       as payment_status,
    nullif(trim(transaction_ref), '') as transaction_ref,
    paid_at,
    created_at,
    updated_at,
    _airbyte_extracted_at             as loaded_at

from {{ source('staging', 'payments') }}
