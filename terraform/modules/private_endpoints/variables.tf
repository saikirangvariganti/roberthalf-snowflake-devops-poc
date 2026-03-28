variable "prefix" {
  description = "Prefix for all resource names"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "uksouth"
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "virtual_network_id" {
  description = "Resource ID of the VNet to link DNS zones to"
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for private endpoint placement"
  type        = string
}

variable "snowflake_privatelink_service_alias" {
  description = "Snowflake Private Link service alias (from Snowflake support ticket)"
  type        = string
}

variable "key_vault_id" {
  description = "Resource ID of the Key Vault for private endpoint"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
