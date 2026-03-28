-- =============================================================================
-- Script: data_quality_checks.sql
-- Description: Automated data quality gate checks for pipeline validation
-- Author: Sai Kiran Goud Variganti
-- Usage: Run as part of CI/CD pipeline — returns 0 rows on PASS
-- =============================================================================

-- ─── DQ Check 1: Null Primary Keys ───────────────────────────────────────
INSERT INTO ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
    (check_name, check_type, target_table, target_column, status,
     fail_count, total_count, fail_pct, threshold_warn, threshold_fail,
     pipeline_run_id)
WITH check_data AS (
    SELECT
        'null_pk_orders'                AS check_name,
        'null_check'                    AS check_type,
        'RAW_DB.LANDING.ORDERS'         AS target_table,
        'ORDER_ID'                      AS target_column,
        count_if(ORDER_ID IS NULL)      AS fail_count,
        count(*)                        AS total_count,
        0.0                             AS threshold_warn,
        0.0                             AS threshold_fail,
        $PIPELINE_RUN_ID                AS pipeline_run_id
    FROM RAW_DB.LANDING.ORDERS
    WHERE _INGESTION_TIMESTAMP >= dateadd('hour', -25, current_timestamp())
)
SELECT
    check_name, check_type, target_table, target_column,
    CASE WHEN fail_count = 0 THEN 'PASS'
         WHEN fail_count / nullif(total_count, 0) > threshold_fail THEN 'FAIL'
         ELSE 'WARN' END             AS status,
    fail_count, total_count,
    round(fail_count / nullif(total_count, 0) * 100, 4) AS fail_pct,
    threshold_warn, threshold_fail, pipeline_run_id
FROM check_data;


-- ─── DQ Check 2: Duplicate Orders ────────────────────────────────────────
INSERT INTO ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
    (check_name, check_type, target_table, target_column, status,
     fail_count, total_count, fail_pct, threshold_warn, threshold_fail,
     pipeline_run_id)
WITH duplicates AS (
    SELECT
        count(*) - count(distinct ORDER_ID)     AS dup_count,
        count(*)                                AS total_count
    FROM RAW_DB.LANDING.ORDERS
    WHERE _INGESTION_TIMESTAMP >= dateadd('hour', -25, current_timestamp())
)
SELECT
    'duplicate_orders'              AS check_name,
    'uniqueness_check'              AS check_type,
    'RAW_DB.LANDING.ORDERS'         AS target_table,
    'ORDER_ID'                      AS target_column,
    CASE WHEN dup_count = 0 THEN 'PASS'
         WHEN dup_count / nullif(total_count, 0) > 0.01 THEN 'FAIL'
         ELSE 'WARN' END             AS status,
    dup_count                       AS fail_count,
    total_count,
    round(dup_count / nullif(total_count, 0) * 100, 4) AS fail_pct,
    0.001                           AS threshold_warn,
    0.01                            AS threshold_fail,
    $PIPELINE_RUN_ID                AS pipeline_run_id
FROM duplicates;


-- ─── DQ Check 3: Referential Integrity — Orders → Customers ──────────────
INSERT INTO ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
    (check_name, check_type, target_table, target_column, status,
     fail_count, total_count, fail_pct, threshold_warn, threshold_fail,
     pipeline_run_id)
WITH orphan_orders AS (
    SELECT
        count_if(c.CUSTOMER_ID IS NULL)         AS orphan_count,
        count(o.ORDER_ID)                       AS total_count
    FROM RAW_DB.LANDING.ORDERS o
    LEFT JOIN RAW_DB.LANDING.CUSTOMERS c
        ON o.CUSTOMER_ID = c.CUSTOMER_ID
    WHERE o._INGESTION_TIMESTAMP >= dateadd('hour', -25, current_timestamp())
)
SELECT
    'orders_customer_referential_integrity'     AS check_name,
    'referential_integrity'                     AS check_type,
    'RAW_DB.LANDING.ORDERS'                     AS target_table,
    'CUSTOMER_ID'                               AS target_column,
    CASE WHEN orphan_count = 0 THEN 'PASS'
         WHEN orphan_count / nullif(total_count, 0) > 0.05 THEN 'FAIL'
         ELSE 'WARN' END                         AS status,
    orphan_count                                AS fail_count,
    total_count,
    round(orphan_count / nullif(total_count, 0) * 100, 4) AS fail_pct,
    0.01                                        AS threshold_warn,
    0.05                                        AS threshold_fail,
    $PIPELINE_RUN_ID                            AS pipeline_run_id
FROM orphan_orders;


-- ─── DQ Check 4: Negative Order Amounts ──────────────────────────────────
INSERT INTO ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
    (check_name, check_type, target_table, target_column, status,
     fail_count, total_count, fail_pct, threshold_warn, threshold_fail,
     pipeline_run_id)
WITH negative_amounts AS (
    SELECT
        count_if(ORDER_TOTAL_AMOUNT < 0)        AS fail_count,
        count(*)                                AS total_count
    FROM RAW_DB.LANDING.ORDERS
    WHERE _INGESTION_TIMESTAMP >= dateadd('hour', -25, current_timestamp())
)
SELECT
    'negative_order_amounts'                    AS check_name,
    'range_check'                               AS check_type,
    'RAW_DB.LANDING.ORDERS'                     AS target_table,
    'ORDER_TOTAL_AMOUNT'                        AS target_column,
    CASE WHEN fail_count = 0 THEN 'PASS'
         WHEN fail_count / nullif(total_count, 0) > 0.001 THEN 'FAIL'
         ELSE 'WARN' END                         AS status,
    fail_count, total_count,
    round(fail_count / nullif(total_count, 0) * 100, 4) AS fail_pct,
    0.0                                         AS threshold_warn,
    0.001                                       AS threshold_fail,
    $PIPELINE_RUN_ID                            AS pipeline_run_id
FROM negative_amounts;


-- ─── DQ Check 5: Data Freshness Check ────────────────────────────────────
-- Alerts if no new data arrived in the last 26 hours
INSERT INTO ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
    (check_name, check_type, target_table, target_column, status,
     fail_count, total_count, fail_pct, threshold_warn, threshold_fail,
     error_message, pipeline_run_id)
WITH freshness AS (
    SELECT
        max(_INGESTION_TIMESTAMP)               AS latest_ingest,
        datediff('hour', max(_INGESTION_TIMESTAMP), current_timestamp()) AS hours_since_last
    FROM RAW_DB.LANDING.ORDERS
)
SELECT
    'orders_data_freshness'                     AS check_name,
    'freshness_check'                           AS check_type,
    'RAW_DB.LANDING.ORDERS'                     AS target_table,
    '_INGESTION_TIMESTAMP'                      AS target_column,
    CASE WHEN hours_since_last <= 24 THEN 'PASS'
         WHEN hours_since_last <= 48 THEN 'WARN'
         ELSE 'FAIL' END                         AS status,
    CASE WHEN hours_since_last > 24 THEN 1 ELSE 0 END AS fail_count,
    1                                           AS total_count,
    hours_since_last                            AS fail_pct,
    24.0                                        AS threshold_warn,
    48.0                                        AS threshold_fail,
    'Last ingest: ' || latest_ingest::varchar   AS error_message,
    $PIPELINE_RUN_ID                            AS pipeline_run_id
FROM freshness;


-- ─── DQ Summary — Return Overall Pipeline Status ─────────────────────────
SELECT
    pipeline_run_id,
    count(*)                                        AS total_checks,
    count_if(status = 'PASS')                       AS passed,
    count_if(status = 'WARN')                       AS warned,
    count_if(status = 'FAIL')                       AS failed,
    CASE WHEN count_if(status = 'FAIL') > 0 THEN 'PIPELINE_FAIL'
         WHEN count_if(status = 'WARN') > 0 THEN 'PIPELINE_WARN'
         ELSE 'PIPELINE_PASS' END                   AS overall_status

FROM ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
WHERE pipeline_run_id = $PIPELINE_RUN_ID
GROUP BY 1;
