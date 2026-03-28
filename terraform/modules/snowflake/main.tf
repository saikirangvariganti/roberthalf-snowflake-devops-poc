terraform {
  required_providers {
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = "~> 0.87"
    }
  }
}

# ─── Snowflake Databases ────────────────────────────────────────────────────
resource "snowflake_database" "raw" {
  name                        = var.raw_database_name
  comment                     = "Raw ingestion layer — landing zone for source data"
  data_retention_time_in_days = var.data_retention_days
}

resource "snowflake_database" "analytics" {
  name                        = var.analytics_database_name
  comment                     = "Analytics layer — curated, business-ready datasets"
  data_retention_time_in_days = var.data_retention_days
}

resource "snowflake_database" "dev" {
  name                        = var.dev_database_name
  comment                     = "Development sandbox database"
  data_retention_time_in_days = 1
}

# ─── Schemas ────────────────────────────────────────────────────────────────
resource "snowflake_schema" "raw_landing" {
  database = snowflake_database.raw.name
  name     = "LANDING"
  comment  = "Raw landing schema — unprocessed source data"
}

resource "snowflake_schema" "analytics_staging" {
  database = snowflake_database.analytics.name
  name     = "STAGING"
  comment  = "Staging schema — cleansed and typed data"
}

resource "snowflake_schema" "analytics_intermediate" {
  database = snowflake_database.analytics.name
  name     = "INTERMEDIATE"
  comment  = "Intermediate schema — business logic applied"
}

resource "snowflake_schema" "analytics_marts" {
  database = snowflake_database.analytics.name
  name     = "MARTS"
  comment  = "Data marts — aggregated, presentation-ready tables"
}

# ─── Warehouses ─────────────────────────────────────────────────────────────
resource "snowflake_warehouse" "etl" {
  name                                = var.etl_warehouse_name
  warehouse_size                      = var.etl_warehouse_size
  auto_suspend                        = 60
  auto_resume                         = true
  initially_suspended                 = true
  statement_timeout_in_seconds        = 3600
  statement_queued_timeout_in_seconds = 600
  comment                             = "ETL/ELT workload warehouse"

  resource_monitor = snowflake_resource_monitor.etl_monitor.name
}

resource "snowflake_warehouse" "analytics" {
  name                                = var.analytics_warehouse_name
  warehouse_size                      = var.analytics_warehouse_size
  auto_suspend                        = 120
  auto_resume                         = true
  initially_suspended                 = true
  statement_timeout_in_seconds        = 1800
  statement_queued_timeout_in_seconds = 300
  comment                             = "Analytics query warehouse"

  resource_monitor = snowflake_resource_monitor.analytics_monitor.name
}

resource "snowflake_warehouse" "dbt" {
  name                                = var.dbt_warehouse_name
  warehouse_size                      = "SMALL"
  auto_suspend                        = 60
  auto_resume                         = true
  initially_suspended                 = true
  statement_timeout_in_seconds        = 7200
  comment                             = "DBT transformation warehouse"
}

# ─── Resource Monitors ──────────────────────────────────────────────────────
resource "snowflake_resource_monitor" "etl_monitor" {
  name         = "${var.environment}_ETL_MONITOR"
  credit_quota = var.etl_credit_quota
  frequency    = "MONTHLY"
  start_timestamp = "IMMEDIATELY"

  notify_triggers     = [50, 75, 90]
  suspend_trigger     = 100
  suspend_immediate_trigger = 110

  notify_users = var.resource_monitor_notify_users
}

resource "snowflake_resource_monitor" "analytics_monitor" {
  name         = "${var.environment}_ANALYTICS_MONITOR"
  credit_quota = var.analytics_credit_quota
  frequency    = "MONTHLY"
  start_timestamp = "IMMEDIATELY"

  notify_triggers     = [50, 80]
  suspend_trigger     = 100
}

# ─── RBAC Roles ─────────────────────────────────────────────────────────────
resource "snowflake_role" "sysadmin_custom" {
  name    = "${var.environment}_SYSADMIN"
  comment = "Custom sysadmin role for ${var.environment} environment"
}

resource "snowflake_role" "etl_role" {
  name    = "${var.environment}_ETL_ROLE"
  comment = "ETL service account role — read/write on raw database"
}

resource "snowflake_role" "analyst_role" {
  name    = "${var.environment}_ANALYST_ROLE"
  comment = "Analyst role — read-only on analytics database"
}

resource "snowflake_role" "dbt_role" {
  name    = "${var.environment}_DBT_ROLE"
  comment = "DBT transformation role — read raw, write analytics"
}

resource "snowflake_role" "data_engineer_role" {
  name    = "${var.environment}_DATA_ENGINEER_ROLE"
  comment = "Data engineer role — full access to dev, read on prod"
}

# ─── Role Grants ────────────────────────────────────────────────────────────
resource "snowflake_role_grants" "etl_to_sysadmin" {
  role_name = snowflake_role.etl_role.name
  roles     = [snowflake_role.sysadmin_custom.name]
}

resource "snowflake_role_grants" "dbt_to_sysadmin" {
  role_name = snowflake_role.dbt_role.name
  roles     = [snowflake_role.sysadmin_custom.name]
}

# ─── Database Grants ────────────────────────────────────────────────────────
resource "snowflake_database_grant" "etl_raw" {
  database_name = snowflake_database.raw.name
  privilege     = "USAGE"
  roles         = [snowflake_role.etl_role.name, snowflake_role.dbt_role.name]
}

resource "snowflake_database_grant" "analyst_analytics" {
  database_name = snowflake_database.analytics.name
  privilege     = "USAGE"
  roles         = [snowflake_role.analyst_role.name, snowflake_role.dbt_role.name]
}

# ─── Warehouse Grants ───────────────────────────────────────────────────────
resource "snowflake_warehouse_grant" "etl_warehouse_usage" {
  warehouse_name = snowflake_warehouse.etl.name
  privilege      = "USAGE"
  roles          = [snowflake_role.etl_role.name]
}

resource "snowflake_warehouse_grant" "analytics_warehouse_usage" {
  warehouse_name = snowflake_warehouse.analytics.name
  privilege      = "USAGE"
  roles          = [snowflake_role.analyst_role.name]
}

resource "snowflake_warehouse_grant" "dbt_warehouse_usage" {
  warehouse_name = snowflake_warehouse.dbt.name
  privilege      = "USAGE"
  roles          = [snowflake_role.dbt_role.name]
}
