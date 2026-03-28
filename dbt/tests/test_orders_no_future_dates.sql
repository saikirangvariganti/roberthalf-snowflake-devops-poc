-- Custom test: Orders should not have order dates in the future
-- Returns rows that violate this rule (non-zero count = test failure)

select
    order_id,
    order_date,
    current_date() as today
from {{ ref('fct_orders') }}
where order_date > current_date()
