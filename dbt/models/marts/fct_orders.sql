{{
  config(
    materialized='incremental',
    incremental_strategy='merge',
    unique_key='surrogate_key',
    cluster_by=['order_date', 'customer_country'],
    tags=['marts', 'finance', 'daily'],
    on_schema_change='sync_all_columns'
  )
}}

/*
  Fact table: Orders
  Grain: one row per order
  Incremental strategy: merge on surrogate_key
  Clustered by order_date and customer_country for query performance
*/

with enriched_orders as (
    select * from {{ ref('int_orders_enriched') }}

    {% if is_incremental() %}
    -- Only process orders updated since the last run
    where updated_at > (select max(updated_at) from {{ this }})
       or order_date  > (select max(order_date)  from {{ this }})
    {% endif %}
),

final as (
    select
        -- Surrogate key (deterministic hash)
        {{ dbt_utils.generate_surrogate_key(['order_id']) }}        as surrogate_key,

        -- Natural key
        order_id,

        -- Foreign key references
        customer_id,
        product_id,

        -- Customer attributes (SCD Type 1 snapshot at order time)
        customer_full_name,
        customer_segment,
        customer_tier,
        customer_country,
        acquisition_channel,

        -- Product attributes
        product_name,
        product_category,
        product_subcategory,
        brand,

        -- Order dimensions
        order_status,
        order_channel,
        order_size_band,
        currency_code,
        is_amount_anomaly,

        -- Financial measures
        order_total_amount,
        quantity_ordered,
        gross_revenue,
        total_cost,
        gross_profit,
        unit_margin,
        round(margin_pct * 100, 2)                                  as margin_pct,
        list_price,
        unit_cost,

        -- Date dimensions
        order_date,
        shipped_date,
        delivered_date,
        cancelled_date,

        -- Fulfillment KPIs
        days_to_ship,
        days_in_transit,
        total_fulfillment_days,

        -- Derived date parts for partitioning/rollups
        date_trunc('month', order_date)                             as order_month,
        date_trunc('quarter', order_date)                           as order_quarter,
        year(order_date)                                            as order_year,

        -- Audit
        created_at,
        updated_at,
        current_timestamp()                                         as dbt_updated_at

    from enriched_orders
)

select * from final
