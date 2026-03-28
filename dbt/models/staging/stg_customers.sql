{{
  config(
    materialized='view',
    tags=['staging', 'customers']
  )
}}

with source as (
    select * from {{ source('raw', 'customers') }}
),

deduplicated as (
    select *,
        row_number() over (
            partition by customer_id
            order by updated_at desc
        ) as row_num
    from source
    where customer_id is not null
),

renamed as (
    select
        -- Primary key
        customer_id::varchar(36)                       as customer_id,

        -- Customer attributes
        trim(first_name)::varchar(100)                 as first_name,
        trim(last_name)::varchar(100)                  as last_name,
        lower(trim(email_address))::varchar(255)       as email_address,
        phone_number::varchar(30)                      as phone_number,

        -- Address
        address_line_1::varchar(255)                   as address_line_1,
        address_line_2::varchar(255)                   as address_line_2,
        city::varchar(100)                             as city,
        state_province::varchar(100)                   as state_province,
        postal_code::varchar(20)                       as postal_code,
        upper(country_code)::varchar(2)                as country_code,

        -- Segmentation
        customer_segment::varchar(50)                  as customer_segment,
        customer_tier::varchar(20)                     as customer_tier,
        acquisition_channel::varchar(50)               as acquisition_channel,
        acquisition_date::date                         as acquisition_date,

        -- Audit
        created_at::timestamp_ntz                      as created_at,
        updated_at::timestamp_ntz                      as updated_at,
        is_active::boolean                             as is_active,
        _ingestion_timestamp::timestamp_ntz            as ingestion_timestamp

    from deduplicated
    where row_num = 1
)

select * from renamed
