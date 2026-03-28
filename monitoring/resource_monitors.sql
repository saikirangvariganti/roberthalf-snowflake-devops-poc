-- =============================================================================
-- Script: resource_monitors.sql
-- Description: Snowflake resource monitor creation and threshold configuration
-- Author: Sai Kiran Goud Variganti
-- Usage: Run as ACCOUNTADMIN during initial environment setup
-- =============================================================================

USE ROLE ACCOUNTADMIN;

-- ─── ETL Resource Monitor ─────────────────────────────────────────────────
CREATE OR REPLACE RESOURCE MONITOR ETL_MONTHLY_MONITOR
    WITH
        CREDIT_QUOTA = 500
        FREQUENCY     = MONTHLY
        START_TIMESTAMP = IMMEDIATELY
        TRIGGERS
            ON 50 PERCENT DO NOTIFY
            ON 75 PERCENT DO NOTIFY
            ON 90 PERCENT DO NOTIFY
            ON 100 PERCENT DO SUSPEND
            ON 110 PERCENT DO SUSPEND_IMMEDIATE;

-- Apply to ETL warehouse
ALTER WAREHOUSE ETL_WH
    SET RESOURCE_MONITOR = ETL_MONTHLY_MONITOR;


-- ─── Analytics Resource Monitor ──────────────────────────────────────────
CREATE OR REPLACE RESOURCE MONITOR ANALYTICS_MONTHLY_MONITOR
    WITH
        CREDIT_QUOTA = 200
        FREQUENCY     = MONTHLY
        START_TIMESTAMP = IMMEDIATELY
        TRIGGERS
            ON 50 PERCENT DO NOTIFY
            ON 80 PERCENT DO NOTIFY
            ON 100 PERCENT DO SUSPEND;

ALTER WAREHOUSE ANALYTICS_WH
    SET RESOURCE_MONITOR = ANALYTICS_MONTHLY_MONITOR;


-- ─── DBT Resource Monitor ────────────────────────────────────────────────
CREATE OR REPLACE RESOURCE_MONITOR DBT_MONTHLY_MONITOR
    WITH
        CREDIT_QUOTA = 300
        FREQUENCY     = MONTHLY
        START_TIMESTAMP = IMMEDIATELY
        TRIGGERS
            ON 60 PERCENT DO NOTIFY
            ON 90 PERCENT DO NOTIFY
            ON 100 PERCENT DO SUSPEND;

ALTER WAREHOUSE DBT_WH
    SET RESOURCE_MONITOR = DBT_MONTHLY_MONITOR;


-- ─── Account-level Monitor ───────────────────────────────────────────────
-- Safety net to prevent runaway costs at account level
CREATE OR REPLACE RESOURCE MONITOR ACCOUNT_SAFETY_MONITOR
    WITH
        CREDIT_QUOTA = 2000
        FREQUENCY     = MONTHLY
        START_TIMESTAMP = IMMEDIATELY
        TRIGGERS
            ON 75 PERCENT DO NOTIFY
            ON 95 PERCENT DO NOTIFY
            ON 100 PERCENT DO SUSPEND_IMMEDIATE;

-- Apply at account level
ALTER ACCOUNT
    SET RESOURCE_MONITOR = ACCOUNT_SAFETY_MONITOR;


-- ─── Monitor Status Query ────────────────────────────────────────────────
-- Run to verify monitor configuration after setup
SHOW RESOURCE MONITORS;

SELECT
    name,
    credit_quota,
    used_credits,
    round(used_credits / credit_quota * 100, 1)     AS pct_used,
    remaining_credits,
    frequency,
    level,
    notify_triggers,
    suspend_trigger,
    suspend_immediate_trigger
FROM SNOWFLAKE.ACCOUNT_USAGE.RESOURCE_MONITORS
WHERE deleted IS NULL
ORDER BY pct_used DESC;
