variable "key_vault_name" {
  description = "Name of the Azure Key Vault (must be globally unique, 3-24 chars)"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{1,22}[a-zA-Z0-9]$", var.key_vault_name))
    error_message = "Key Vault name must be 3-24 alphanumeric characters and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region for Key Vault deployment"
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
  sensitive   = true
}

variable "devops_service_principal_object_id" {
  description = "Object ID of the Azure DevOps service principal"
  type        = string
  sensitive   = true
}

variable "app_service_principal_object_id" {
  description = "Object ID of the application service principal"
  type        = string
  sensitive   = true
}

variable "allowed_ip_ranges" {
  description = "List of IP ranges allowed to access Key Vault"
  type        = list(string)
  default     = []
}

variable "allowed_subnet_ids" {
  description = "List of subnet IDs with access to Key Vault"
  type        = list(string)
  default     = []
}

variable "snowflake_account" {
  description = "Snowflake account identifier"
  type        = string
  sensitive   = true
}

variable "snowflake_username" {
  description = "Snowflake service account username"
  type        = string
  sensitive   = true
}

variable "snowflake_private_key_pem" {
  description = "RSA private key PEM for Snowflake key-pair authentication"
  type        = string
  sensitive   = true
}

variable "snowflake_etl_password" {
  description = "Password for Snowflake ETL service account"
  type        = string
  sensitive   = true
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics workspace for diagnostics"
  type        = string
}

variable "tags" {
  description = "Map of tags to apply to all resources"
  type        = map(string)
  default     = {}
}
