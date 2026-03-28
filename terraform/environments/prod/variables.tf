variable "snowflake_account" {
  type      = string
  sensitive = true
}

variable "snowflake_username" {
  type      = string
  sensitive = true
}

variable "snowflake_private_key_passphrase" {
  type      = string
  sensitive = true
  default   = ""
}

variable "snowflake_private_key_pem" {
  type      = string
  sensitive = true
}

variable "snowflake_etl_password" {
  type      = string
  sensitive = true
}

variable "azure_subscription_id" {
  type      = string
  sensitive = true
}

variable "azure_tenant_id" {
  type      = string
  sensitive = true
}

variable "azure_location" {
  type    = string
  default = "uksouth"
}

variable "resource_group_name" {
  type    = string
  default = "rg-snowflake-devops-prod"
}

variable "devops_sp_object_id" {
  type      = string
  sensitive = true
}

variable "app_sp_object_id" {
  type      = string
  sensitive = true
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "virtual_network_id" {
  type = string
}

variable "private_endpoint_subnet_id" {
  type = string
}

variable "allowed_subnet_ids" {
  type    = list(string)
  default = []
}

variable "snowflake_privatelink_service_alias" {
  type = string
}

variable "resource_monitor_notify_users" {
  type    = list(string)
  default = []
}
