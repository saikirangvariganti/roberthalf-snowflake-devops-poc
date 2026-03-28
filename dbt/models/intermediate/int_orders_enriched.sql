{{
  config(
    materialized='ephemeral',
    tags=['intermediate', 'orders']
  )
}}

/*
  Intermediate model: Enriches orders with customer and product context.
  Applies business logic:
    - Calculate gross margin per order line
    - Classify order size (small / medium / large)
    - Flag orders with anomalous amounts
    - Compute fulfillment duration in days
*/

with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

enriched as (
    select
        -- Order identity
        o.order_id,
        o.customer_id,
        o.product_id,

        -- Customer context
        c.first_name || ' ' || c.last_name   as customer_full_name,
        c.customer_segment,
        c.customer_tier,
        c.country_code                        as customer_country,
        c.acquisition_channel,

        -- Product context
        p.product_name,
        p.product_category,
        p.product_subcategory,
        p.brand,
        p.unit_cost,
        p.unit_price                          as list_price,

        -- Order financials
        o.order_total_amount,
        o.quantity_ordered,
        o.currency_code,
        o.order_channel,
        o.order_status,

        -- Derived financial metrics
        (p.unit_price * o.quantity_ordered)                         as gross_revenue,
        (p.unit_cost  * o.quantity_ordered)                         as total_cost,
        (p.unit_price - p.unit_cost)                                as unit_margin,
        ((p.unit_price - p.unit_cost) / nullif(p.unit_price, 0))    as margin_pct,
        (p.unit_price * o.quantity_ordered)
            - (p.unit_cost * o.quantity_ordered)                    as gross_profit,

        -- Order sizing classification
        case
            when o.order_total_amount < 100   then 'small'
            when o.order_total_amount < 1000  then 'medium'
            when o.order_total_amount < 10000 then 'large'
            else 'enterprise'
        end                                                         as order_size_band,

        -- Anomaly flag: order total deviates >50% from expected (qty * list_price)
        case
            when abs(o.order_total_amount
                     - (p.unit_price * o.quantity_ordered))
                 / nullif(p.unit_price * o.quantity_ordered, 0) > 0.5
            then true else false
        end                                                         as is_amount_anomaly,

        -- Fulfillment metrics
        o.order_date,
        o.shipped_date,
        o.delivered_date,
        o.cancelled_date,
        datediff('day', o.order_date, o.shipped_date)               as days_to_ship,
        datediff('day', o.shipped_date, o.delivered_date)           as days_in_transit,
        datediff('day', o.order_date, o.delivered_date)             as total_fulfillment_days,

        -- Audit
        o.created_at,
        o.updated_at,
        o.ingestion_timestamp

    from orders o
    left join customers c on o.customer_id = c.customer_id
    left join products  p on o.product_id  = p.product_id
)

select * from enriched
