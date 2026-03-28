-- =============================================================================
-- Migration: V2__add_analytics_tables.sql
-- Description: Create analytics database tables and audit infrastructure
-- Author: Sai Kiran Goud Variganti
-- Date: 2024-02-01
-- =============================================================================

-- ─── Analytics Staging Tables ────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS ANALYTICS_DB.STAGING.STG_ORDERS (
    ORDER_ID                VARCHAR(36)      NOT NULL,
    CUSTOMER_ID             VARCHAR(36),
    PRODUCT_ID              VARCHAR(36),
    ORDER_STATUS            VARCHAR(50),
    ORDER_CHANNEL           VARCHAR(50),
    ORDER_TOTAL_AMOUNT      DECIMAL(18, 2),
    CURRENCY_CODE           VARCHAR(3),
    QUANTITY_ORDERED        INTEGER,
    ORDER_DATE              DATE,
    SHIPPED_DATE            DATE,
    DELIVERED_DATE          DATE,
    CANCELLED_DATE          DATE,
    CREATED_AT              TIMESTAMP_NTZ,
    UPDATED_AT              TIMESTAMP_NTZ,
    SOURCE_SYSTEM           VARCHAR(50),
    INGESTION_TIMESTAMP     TIMESTAMP_NTZ,
    CONSTRAINT PK_STG_ORDERS PRIMARY KEY (ORDER_ID)
);

CREATE TABLE IF NOT EXISTS ANALYTICS_DB.STAGING.STG_CUSTOMERS (
    CUSTOMER_ID             VARCHAR(36)      NOT NULL,
    FIRST_NAME              VARCHAR(100),
    LAST_NAME               VARCHAR(100),
    EMAIL_ADDRESS           VARCHAR(255),
    PHONE_NUMBER            VARCHAR(30),
    ADDRESS_LINE_1          VARCHAR(255),
    ADDRESS_LINE_2          VARCHAR(255),
    CITY                    VARCHAR(100),
    STATE_PROVINCE          VARCHAR(100),
    POSTAL_CODE             VARCHAR(20),
    COUNTRY_CODE            VARCHAR(2),
    CUSTOMER_SEGMENT        VARCHAR(50),
    CUSTOMER_TIER           VARCHAR(20),
    ACQUISITION_CHANNEL     VARCHAR(50),
    ACQUISITION_DATE        DATE,
    IS_ACTIVE               BOOLEAN,
    CREATED_AT              TIMESTAMP_NTZ,
    UPDATED_AT              TIMESTAMP_NTZ,
    INGESTION_TIMESTAMP     TIMESTAMP_NTZ,
    CONSTRAINT PK_STG_CUSTOMERS PRIMARY KEY (CUSTOMER_ID)
);

-- ─── DBT Run Audit Log ───────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS ANALYTICS_DB.MARTS.DBT_RUN_LOG (
    RUN_ID              VARCHAR(36)      NOT NULL,
    RUN_STARTED_AT      TIMESTAMP_NTZ,
    TARGET_NAME         VARCHAR(50),
    DBT_VERSION         VARCHAR(20),
    MODELS_COUNT        INTEGER,
    CREATED_AT          TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    CONSTRAINT PK_DBT_RUN_LOG PRIMARY KEY (RUN_ID)
);

-- ─── Data Quality Results Table ──────────────────────────────────────────

CREATE TABLE IF NOT EXISTS ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS (
    CHECK_ID            VARCHAR(36)      DEFAULT UUID_STRING(),
    CHECK_NAME          VARCHAR(255)     NOT NULL,
    CHECK_TYPE          VARCHAR(50),
    TARGET_TABLE        VARCHAR(500),
    TARGET_COLUMN       VARCHAR(255),
    STATUS              VARCHAR(20),     -- PASS / FAIL / WARN
    FAIL_COUNT          INTEGER          DEFAULT 0,
    TOTAL_COUNT         INTEGER,
    FAIL_PCT            DECIMAL(10, 4),
    THRESHOLD_warn      DECIMAL(10, 4),
    THRESHOLD_fail      DECIMAL(10, 4),
    ERROR_MESSAGE       VARCHAR(2000),
    CHECKED_AT          TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    PIPELINE_RUN_ID     VARCHAR(100),
    CONSTRAINT PK_DQ_RESULTS PRIMARY KEY (CHECK_ID)
);

-- ─── Indexes / Clustering ────────────────────────────────────────────────

ALTER TABLE ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS
    CLUSTER BY (CHECKED_AT, STATUS);

COMMENT ON TABLE ANALYTICS_DB.MARTS.DBT_RUN_LOG IS 'Tracks all dbt invocations for observability';
COMMENT ON TABLE ANALYTICS_DB.MARTS.DATA_QUALITY_RESULTS IS 'Persists data quality gate results per pipeline run';
