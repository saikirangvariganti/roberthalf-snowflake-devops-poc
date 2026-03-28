-- =============================================================================
-- Migration: V1__initial_schema.sql
-- Description: Initial Snowflake schema setup — raw landing zone tables
-- Author: Sai Kiran Goud Variganti
-- Date: 2024-01-15
-- =============================================================================

-- ─── Raw Database Tables ──────────────────────────────────────────────────

-- Orders raw landing table
CREATE TABLE IF NOT EXISTS RAW_DB.LANDING.ORDERS (
    ORDER_ID                VARCHAR(36)      NOT NULL,
    CUSTOMER_ID             VARCHAR(36),
    PRODUCT_ID              VARCHAR(36),
    ORDER_STATUS            VARCHAR(50),
    ORDER_CHANNEL           VARCHAR(50),
    ORDER_TOTAL_AMOUNT      DECIMAL(18, 2),
    CURRENCY_CODE           VARCHAR(3)       DEFAULT 'GBP',
    QUANTITY_ORDERED        INTEGER,
    ORDER_DATE              DATE,
    SHIPPED_DATE            DATE,
    DELIVERED_DATE          DATE,
    CANCELLED_DATE          DATE,
    CREATED_AT              TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    _SOURCE_SYSTEM          VARCHAR(50),
    _INGESTION_TIMESTAMP    TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    _FILE_NAME              VARCHAR(500),
    _BATCH_ID               VARCHAR(100),
    CONSTRAINT PK_ORDERS PRIMARY KEY (ORDER_ID)
);

-- Customers raw landing table
CREATE TABLE IF NOT EXISTS RAW_DB.LANDING.CUSTOMERS (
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
    IS_ACTIVE               BOOLEAN          DEFAULT TRUE,
    CREATED_AT              TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    _INGESTION_TIMESTAMP    TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    CONSTRAINT PK_CUSTOMERS PRIMARY KEY (CUSTOMER_ID)
);

-- Products raw landing table
CREATE TABLE IF NOT EXISTS RAW_DB.LANDING.PRODUCTS (
    PRODUCT_ID              VARCHAR(36)      NOT NULL,
    SKU                     VARCHAR(50),
    PRODUCT_NAME            VARCHAR(255),
    PRODUCT_CATEGORY        VARCHAR(100),
    PRODUCT_SUBCATEGORY     VARCHAR(100),
    BRAND                   VARCHAR(100),
    UNIT_COST               DECIMAL(18, 4),
    UNIT_PRICE              DECIMAL(18, 4),
    CURRENCY_CODE           VARCHAR(3)       DEFAULT 'GBP',
    IS_ACTIVE               BOOLEAN          DEFAULT TRUE,
    LAUNCH_DATE             DATE,
    DISCONTINUE_DATE        DATE,
    WEIGHT_KG               DECIMAL(10, 3),
    CREATED_AT              TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    UPDATED_AT              TIMESTAMP_NTZ    DEFAULT CURRENT_TIMESTAMP(),
    CONSTRAINT PK_PRODUCTS PRIMARY KEY (PRODUCT_ID)
);

-- Flyway schema history (managed by Flyway automatically, but documented here)
-- Flyway will create its own FLYWAY_SCHEMA_HISTORY table in the target schema.

COMMENT ON TABLE RAW_DB.LANDING.ORDERS IS 'Raw order transactions — landing zone';
COMMENT ON TABLE RAW_DB.LANDING.CUSTOMERS IS 'Raw customer master data — landing zone';
COMMENT ON TABLE RAW_DB.LANDING.PRODUCTS IS 'Raw product catalog — landing zone';
