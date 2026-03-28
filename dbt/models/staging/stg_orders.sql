{{
  config(
    materialized='view',
    tags=['staging', 'orders']
  )
}}

with source as (
    select * from {{ source('raw', 'orders') }}
),

renamed as (
    select
        -- Primary key
        order_id::varchar(36)                          as order_id,

        -- Foreign keys
        customer_id::varchar(36)                       as customer_id,
        product_id::varchar(36)                        as product_id,

        -- Order attributes
        order_status::varchar(50)                      as order_status,
        upper(trim(order_channel))::varchar(50)        as order_channel,
        order_total_amount::decimal(18, 2)             as order_total_amount,
        currency_code::varchar(3)                      as currency_code,
        quantity_ordered::integer                      as quantity_ordered,

        -- Dates
        order_date::date                               as order_date,
        shipped_date::date                             as shipped_date,
        delivered_date::date                           as delivered_date,
        cancelled_date::date                           as cancelled_date,

        -- Audit fields
        created_at::timestamp_ntz                      as created_at,
        updated_at::timestamp_ntz                      as updated_at,
        _source_system::varchar(50)                    as source_system,
        _ingestion_timestamp::timestamp_ntz            as ingestion_timestamp

    from source
    where order_id is not null
      and order_total_amount >= 0
)

select * from renamed
