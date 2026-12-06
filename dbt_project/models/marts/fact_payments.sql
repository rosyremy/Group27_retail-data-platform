select
    {{ dbt_utils.generate_surrogate_key(['payment_id']) }} as payment_key,
    payment_id,
    order_id,
    payment_method,
    payment_status,
    amount,
    paid_at,
    created_at
from {{ ref('stg_payments') }}