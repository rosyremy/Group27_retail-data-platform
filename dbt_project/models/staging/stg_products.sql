
select
    product_id,
    upper(trim(sku))              as sku,
    initcap(trim(product_name))   as product_name,
    category_id,
    coalesce(is_active, false)    as is_active,
    cost_price,
    unit_price,
    created_at,
    updated_at,
    _airbyte_extracted_at        as loaded_at

from {{ source('staging', 'products') }}
