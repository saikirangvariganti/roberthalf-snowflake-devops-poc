-- =============================================================================
-- Script: warehouse_monitor.sql
-- Description: Snowflake warehouse utilization monitoring and credit analysis
-- Author: Sai Kiran Goud Variganti
-- Usage: Schedule via Snowflake Tasks or run ad-hoc as SYSADMIN
-- =============================================================================

USE ROLE SYSADMIN;
USE WAREHOUSE ${MONITORING_WAREHOUSE};

-- ─── 1. Current Warehouse State ──────────────────────────────────────────
-- Shows all warehouses with current state and configuration
SELECT
    name                        AS warehouse_name,
    state                       AS current_state,  -- STARTED / SUSPENDED / RESIZING
    type                        AS warehouse_type,
    size                        AS warehouse_size,
    auto_suspend                AS auto_suspend_seconds,
    auto_resume                 AS auto_resume_enabled,
    resource_monitor            AS resource_monitor_name,
    created_on,
    comment
FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()))
UNION ALL
SELECT * FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSES
WHERE deleted IS NULL
ORDER BY name;


-- ─── 2. Daily Credit Consumption per Warehouse (Last 30 Days) ───────────
SELECT
    warehouse_name,
    date_trunc('day', start_time)                   AS usage_date,
    sum(credits_used)                               AS total_credits_used,
    sum(credits_used_compute)                       AS compute_credits,
    sum(credits_used_cloud_services)                AS cloud_service_credits,
    round(sum(credits_used) * 3.0, 2)              AS estimated_cost_usd,  -- $3/credit (approximate)
    count(distinct query_id)                        AS query_count,
    max(warehouse_size)                             AS max_size_used

FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE start_time >= dateadd('day', -30, current_timestamp())
GROUP BY 1, 2
ORDER BY usage_date DESC, total_credits_used DESC;


-- ─── 3. Warehouse Queue Depth Analysis ───────────────────────────────────
-- Identifies warehouses with high queuing (spill to disk or scale-up needed)
SELECT
    warehouse_name,
    date_trunc('hour', start_time)                  AS hour_bucket,
    avg(avg_running)                                AS avg_concurrent_queries,
    avg(avg_queued_load)                            AS avg_queued_load,
    max(avg_queued_load)                            AS peak_queue_depth,
    avg(avg_blocked)                                AS avg_blocked_queries,
    sum(credits_used)                               AS credits_this_hour

FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_LOAD_HISTORY
WHERE start_time >= dateadd('day', -7, current_timestamp())
GROUP BY 1, 2
HAVING avg_queued_load > 0.5  -- Flag hours with significant queuing
ORDER BY peak_queue_depth DESC
LIMIT 50;


-- ─── 4. Long-Running Queries Alert ───────────────────────────────────────
-- Queries that exceeded 5 minutes — candidates for optimization
SELECT
    query_id,
    query_type,
    warehouse_name,
    warehouse_size,
    user_name,
    role_name,
    database_name,
    schema_name,
    round(total_elapsed_time / 1000, 1)             AS elapsed_seconds,
    round(execution_time / 1000, 1)                 AS execution_seconds,
    round(compilation_time / 1000, 1)               AS compile_seconds,
    round(queued_provisioning_time / 1000, 1)       AS queue_seconds,
    bytes_scanned / 1024 / 1024 / 1024             AS gb_scanned,
    rows_produced,
    credits_used_cloud_services,
    query_tag,
    left(query_text, 200)                           AS query_preview,
    start_time

FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= dateadd('day', -7, current_timestamp())
  AND total_elapsed_time > 300000  -- 5 minutes in ms
  AND execution_status = 'SUCCESS'
ORDER BY total_elapsed_time DESC
LIMIT 100;


-- ─── 5. Resource Monitor Status ──────────────────────────────────────────
SELECT
    name                                        AS monitor_name,
    credit_quota,
    used_credits,
    round(used_credits / credit_quota * 100, 1) AS pct_used,
    frequency,
    start_time,
    end_time,
    notify_triggers,
    suspend_trigger,
    suspend_immediate_trigger,
    level

FROM SNOWFLAKE.ACCOUNT_USAGE.RESOURCE_MONITORS
WHERE deleted IS NULL
ORDER BY pct_used DESC;


-- ─── 6. Warehouse Auto-Suspend Efficiency ────────────────────────────────
-- Shows idle time that could indicate over-sized warehouses
SELECT
    warehouse_name,
    count(*) AS total_sessions,
    avg(datediff('second', start_time, end_time))   AS avg_session_seconds,
    sum(credits_used)                               AS total_credits,
    sum(credits_used_cloud_services)                AS cloud_credits,
    round(
        sum(credits_used_cloud_services) / nullif(sum(credits_used), 0) * 100, 1
    )                                               AS cloud_pct_of_total,
    -- Cloud services > 10% of total = potential issue
    case when round(
        sum(credits_used_cloud_services) / nullif(sum(credits_used), 0) * 100, 1
    ) > 10 then 'REVIEW' else 'OK' end             AS cloud_usage_flag

FROM SNOWFLAKE.ACCOUNT_USAGE.WAREHOUSE_METERING_HISTORY
WHERE start_time >= dateadd('day', -30, current_timestamp())
GROUP BY 1
ORDER BY cloud_pct_of_total DESC;
