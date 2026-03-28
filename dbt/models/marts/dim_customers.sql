{{
  config(
    materialized='table',
    tags=['marts', 'customers'],
    cluster_by=['customer_segment', 'country_code']
  )
}}

/*
  Dimension table: Customers
  Grain: one row per customer (current state — SCD Type 1)
  Enriched with lifetime value metrics derived from order history
*/

with customers as (
    select * from {{ ref('stg_customers') }}
),

order_metrics as (
    select
        customer_id,
        count(distinct order_id)                                as lifetime_order_count,
        sum(order_total_amount)                                 as lifetime_revenue,
        avg(order_total_amount)                                 as avg_order_value,
        min(order_date)                                         as first_order_date,
        max(order_date)                                         as last_order_date,
        datediff('day', min(order_date), max(order_date))       as customer_tenure_days,
        count(case when order_status = 'returned' then 1 end)   as return_count,
        count(case when order_status = 'cancelled' then 1 end)  as cancel_count

    from {{ ref('fct_orders') }}
    group by customer_id
),

final as (
    select
        -- PK
        {{ dbt_utils.generate_surrogate_key(['c.customer_id']) }}  as customer_surrogate_key,
        c.customer_id,

        -- Personal info
        c.first_name,
        c.last_name,
        c.first_name || ' ' || c.last_name                         as full_name,
        c.email_address,
        c.phone_number,

        -- Address
        c.address_line_1,
        c.address_line_2,
        c.city,
        c.state_province,
        c.postal_code,
        c.country_code,

        -- Segmentation
        c.customer_segment,
        c.customer_tier,
        c.acquisition_channel,
        c.acquisition_date,

        -- Lifetime metrics
        coalesce(om.lifetime_order_count, 0)                        as lifetime_order_count,
        coalesce(om.lifetime_revenue, 0)                            as lifetime_revenue,
        coalesce(om.avg_order_value, 0)                             as avg_order_value,
        om.first_order_date,
        om.last_order_date,
        coalesce(om.customer_tenure_days, 0)                        as customer_tenure_days,
        coalesce(om.return_count, 0)                                as return_count,
        coalesce(om.cancel_count, 0)                                as cancel_count,

        -- Derived classifications
        case
            when coalesce(om.lifetime_revenue, 0) >= 50000 then 'platinum'
            when coalesce(om.lifetime_revenue, 0) >= 10000 then 'gold'
            when coalesce(om.lifetime_revenue, 0) >= 1000  then 'silver'
            else 'bronze'
        end                                                         as value_tier,

        case
            when datediff('day', om.last_order_date, current_date()) <= 30  then 'active'
            when datediff('day', om.last_order_date, current_date()) <= 90  then 'at_risk'
            when datediff('day', om.last_order_date, current_date()) <= 365 then 'lapsed'
            else 'churned'
        end                                                         as engagement_status,

        -- Status
        c.is_active,

        -- Audit
        c.created_at,
        c.updated_at,
        current_timestamp()                                         as dbt_updated_at

    from customers c
    left join order_metrics om on c.customer_id = om.customer_id
)

select * from final
