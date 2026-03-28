{{
  config(
    materialized='view',
    tags=['staging', 'products']
  )
}}

with source as (
    select * from {{ source('raw', 'products') }}
),

renamed as (
    select
        product_id::varchar(36)              as product_id,
        sku::varchar(50)                     as sku,
        product_name::varchar(255)           as product_name,
        product_category::varchar(100)       as product_category,
        product_subcategory::varchar(100)    as product_subcategory,
        brand::varchar(100)                  as brand,
        unit_cost::decimal(18, 4)            as unit_cost,
        unit_price::decimal(18, 4)           as unit_price,
        currency_code::varchar(3)            as currency_code,
        is_active::boolean                   as is_active,
        launch_date::date                    as launch_date,
        discontinue_date::date               as discontinue_date,
        weight_kg::decimal(10, 3)            as weight_kg,
        created_at::timestamp_ntz            as created_at,
        updated_at::timestamp_ntz            as updated_at

    from source
    where product_id is not null
      and unit_price > 0
)

select * from renamed
