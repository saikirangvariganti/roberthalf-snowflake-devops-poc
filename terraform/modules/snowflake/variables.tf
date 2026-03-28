variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "raw_database_name" {
  description = "Name of the raw/landing database"
  type        = string
  default     = "RAW_DB"
}

variable "analytics_database_name" {
  description = "Name of the analytics database"
  type        = string
  default     = "ANALYTICS_DB"
}

variable "dev_database_name" {
  description = "Name of the development sandbox database"
  type        = string
  default     = "DEV_DB"
}

variable "etl_warehouse_name" {
  description = "Name of the ETL warehouse"
  type        = string
  default     = "ETL_WH"
}

variable "analytics_warehouse_name" {
  description = "Name of the analytics query warehouse"
  type        = string
  default     = "ANALYTICS_WH"
}

variable "dbt_warehouse_name" {
  description = "Name of the DBT transformation warehouse"
  type        = string
  default     = "DBT_WH"
}

variable "etl_warehouse_size" {
  description = "Size of the ETL warehouse (XSMALL, SMALL, MEDIUM, LARGE)"
  type        = string
  default     = "SMALL"
}

variable "analytics_warehouse_size" {
  description = "Size of the analytics warehouse"
  type        = string
  default     = "SMALL"
}

variable "data_retention_days" {
  description = "Number of days for Time Travel data retention"
  type        = number
  default     = 7
  validation {
    condition     = var.data_retention_days >= 0 && var.data_retention_days <= 90
    error_message = "Data retention must be between 0 and 90 days."
  }
}

variable "etl_credit_quota" {
  description = "Monthly credit quota for ETL resource monitor"
  type        = number
  default     = 100
}

variable "analytics_credit_quota" {
  description = "Monthly credit quota for analytics resource monitor"
  type        = number
  default     = 50
}

variable "resource_monitor_notify_users" {
  description = "List of Snowflake users to notify when thresholds are hit"
  type        = list(string)
  default     = []
}
