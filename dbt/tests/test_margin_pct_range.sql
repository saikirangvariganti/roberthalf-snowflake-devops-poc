-- Custom test: Gross margin percentage should be between -100% and 100%
-- Extreme values indicate data quality issues in cost/price data

select
    order_id,
    margin_pct,
    gross_profit,
    gross_revenue
from {{ ref('fct_orders') }}
where margin_pct < -100
   or margin_pct > 100
