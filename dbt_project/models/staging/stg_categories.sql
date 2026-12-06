select
    category_id,
    initcap(trim(category_name))        as category_name,
    nullif(trim(description), '')       as description,
    created_at,
    updated_at,
    _airbyte_extracted_at               as loaded_at

from {{ source('staging', 'categories') }}