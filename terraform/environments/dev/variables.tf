variable "snowflake_account" {
  description = "Snowflake account identifier"
  type        = string
  sensitive   = true
}

variable "snowflake_username" {
  description = "Snowflake deployment service account username"
  type        = string
  sensitive   = true
}

variable "snowflake_private_key_passphrase" {
  description = "Passphrase for the Snowflake RSA private key"
  type        = string
  sensitive   = true
  default     = ""
}

variable "snowflake_private_key_pem" {
  description = "RSA private key PEM string for Key Vault storage"
  type        = string
  sensitive   = true
}

variable "snowflake_etl_password" {
  description = "Password for Snowflake ETL service account"
  type        = string
  sensitive   = true
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

variable "azure_tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
  sensitive   = true
}

variable "azure_location" {
  description = "Azure region"
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "Azure resource group for dev resources"
  type        = string
  default     = "rg-snowflake-devops-dev"
}

variable "devops_sp_object_id" {
  description = "Azure DevOps service principal object ID"
  type        = string
  sensitive   = true
}

variable "app_sp_object_id" {
  description = "Application service principal object ID"
  type        = string
  sensitive   = true
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID"
  type        = string
}
