output "raw_database_name" {
  description = "Name of the raw database"
  value       = snowflake_database.raw.name
}

output "analytics_database_name" {
  description = "Name of the analytics database"
  value       = snowflake_database.analytics.name
}

output "etl_warehouse_name" {
  description = "Name of the ETL warehouse"
  value       = snowflake_warehouse.etl.name
}

output "analytics_warehouse_name" {
  description = "Name of the analytics warehouse"
  value       = snowflake_warehouse.analytics.name
}

output "dbt_warehouse_name" {
  description = "Name of the DBT warehouse"
  value       = snowflake_warehouse.dbt.name
}

output "etl_role_name" {
  description = "Name of the ETL service role"
  value       = snowflake_role.etl_role.name
}

output "analyst_role_name" {
  description = "Name of the analyst role"
  value       = snowflake_role.analyst_role.name
}

output "dbt_role_name" {
  description = "Name of the DBT role"
  value       = snowflake_role.dbt_role.name
}

output "staging_schema_name" {
  description = "Full path to the staging schema"
  value       = "${snowflake_database.analytics.name}.${snowflake_schema.analytics_staging.name}"
}

output "marts_schema_name" {
  description = "Full path to the marts schema"
  value       = "${snowflake_database.analytics.name}.${snowflake_schema.analytics_marts.name}"
}
