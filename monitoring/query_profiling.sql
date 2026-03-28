-- =============================================================================
-- Script: query_profiling.sql
-- Description: Query performance profiling and optimization analysis
-- Author: Sai Kiran Goud Variganti
-- Usage: Run ad-hoc by data engineers to identify performance bottlenecks
-- =============================================================================

USE ROLE SYSADMIN;

-- ─── 1. Top 20 Most Expensive Queries (Last 7 Days) ──────────────────────
SELECT
    query_id,
    query_type,
    warehouse_name,
    warehouse_size,
    user_name,
    role_name,
    round(total_elapsed_time / 1000 / 60, 2)        AS elapsed_minutes,
    round(execution_time / 1000 / 60, 2)            AS exec_minutes,
    round(bytes_scanned / 1024 / 1024 / 1024, 2)   AS gb_scanned,
    round(bytes_written / 1024 / 1024 / 1024, 2)   AS gb_written,
    round(bytes_spilled_to_local_storage / 1024 / 1024 / 1024, 2) AS gb_spilled_local,
    round(bytes_spilled_to_remote_storage / 1024 / 1024 / 1024, 2) AS gb_spilled_remote,
    partitions_scanned,
    partitions_total,
    round(partitions_scanned / nullif(partitions_total, 0) * 100, 1) AS partition_scan_pct,
    rows_produced,
    query_tag,
    left(query_text, 300)                           AS query_preview,
    start_time

FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= dateadd('day', -7, current_timestamp())
  AND execution_status = 'SUCCESS'
  AND warehouse_name IS NOT NULL
ORDER BY total_elapsed_time DESC
LIMIT 20;


-- ─── 2. Queries with Full Table Scans (Poor Clustering) ──────────────────
-- High partition_scan_pct means clustering is not helping
SELECT
    query_id,
    warehouse_name,
    user_name,
    round(total_elapsed_time / 1000, 1)             AS elapsed_seconds,
    partitions_scanned,
    partitions_total,
    round(partitions_scanned / nullif(partitions_total, 0) * 100, 1) AS scan_pct,
    round(bytes_scanned / 1024 / 1024 / 1024, 2)   AS gb_scanned,
    left(query_text, 200)                           AS query_preview,
    start_time

FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= dateadd('day', -7, current_timestamp())
  AND execution_status = 'SUCCESS'
  AND partitions_total > 100  -- Significant table
  AND partitions_scanned / nullif(partitions_total, 0) > 0.8  -- Scanning >80% = full scan
ORDER BY gb_scanned DESC
LIMIT 30;


-- ─── 3. Memory Spill Analysis ────────────────────────────────────────────
-- Spilling to disk/remote means warehouse is undersized for these queries
SELECT
    query_id,
    warehouse_name,
    warehouse_size,
    round(bytes_spilled_to_local_storage / 1024 / 1024 / 1024, 2)  AS gb_spilled_local,
    round(bytes_spilled_to_remote_storage / 1024 / 1024 / 1024, 2) AS gb_spilled_remote,
    round(total_elapsed_time / 1000, 1)             AS elapsed_seconds,
    user_name,
    left(query_text, 200)                           AS query_preview,
    start_time,
    -- Recommendation
    CASE
        WHEN bytes_spilled_to_remote_storage > 1073741824  -- > 1 GB remote spill
        THEN 'UPSIZE_WAREHOUSE_IMMEDIATELY'
        WHEN bytes_spilled_to_local_storage > 1073741824
        THEN 'CONSIDER_WAREHOUSE_UPSIZE'
        ELSE 'MONITOR'
    END                                             AS recommendation

FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= dateadd('day', -7, current_timestamp())
  AND execution_status = 'SUCCESS'
  AND (bytes_spilled_to_local_storage > 0 OR bytes_spilled_to_remote_storage > 0)
ORDER BY bytes_spilled_to_remote_storage DESC, bytes_spilled_to_local_storage DESC
LIMIT 30;


-- ─── 4. Clustering Health for Key Tables ─────────────────────────────────
SELECT
    table_name,
    clustering_key,
    average_overlaps,
    average_depth,
    -- Low overlap + depth = good clustering
    CASE
        WHEN average_depth < 3   THEN 'EXCELLENT'
        WHEN average_depth < 6   THEN 'GOOD'
        WHEN average_depth < 10  THEN 'NEEDS_ATTENTION'
        ELSE 'RECLUSTER_REQUIRED'
    END                                             AS clustering_health

FROM TABLE(
    INFORMATION_SCHEMA.SYSTEM$CLUSTERING_INFORMATION(
        'ANALYTICS_DB.MARTS.FCT_ORDERS',
        '(ORDER_DATE, CUSTOMER_COUNTRY)'
    )
);


-- ─── 5. DBT Model Performance Tracking ───────────────────────────────────
-- Track dbt model run times via QUERY_TAG
SELECT
    query_tag,
    warehouse_name,
    count(*)                                        AS run_count,
    avg(round(total_elapsed_time / 1000, 1))        AS avg_seconds,
    max(round(total_elapsed_time / 1000, 1))        AS max_seconds,
    min(round(total_elapsed_time / 1000, 1))        AS min_seconds,
    sum(round(bytes_scanned / 1024 / 1024 / 1024, 2)) AS total_gb_scanned,
    date_trunc('day', start_time)                   AS run_date

FROM SNOWFLAKE.ACCOUNT_USAGE.QUERY_HISTORY
WHERE start_time >= dateadd('day', -30, current_timestamp())
  AND query_tag LIKE 'dbt_%'
  AND execution_status = 'SUCCESS'
GROUP BY 1, 2, 8
ORDER BY run_date DESC, avg_seconds DESC;
