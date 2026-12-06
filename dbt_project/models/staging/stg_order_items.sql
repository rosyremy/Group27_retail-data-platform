select
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    coalesce(discount_pct, 0)                    as discount_pct,
    created_at,
    updated_at,
    _airbyte_extracted_at                        as loaded_at
from {{ source('staging', 'order_items') }}
where quantity > 0