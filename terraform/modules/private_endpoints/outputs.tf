output "snowflake_private_endpoint_id" {
  description = "Resource ID of the Snowflake private endpoint"
  value       = azurerm_private_endpoint.snowflake_privatelink.id
}

output "keyvault_private_endpoint_id" {
  description = "Resource ID of the Key Vault private endpoint"
  value       = azurerm_private_endpoint.keyvault.id
}

output "snowflake_private_ip" {
  description = "Private IP address allocated to the Snowflake endpoint"
  value       = azurerm_private_endpoint.snowflake_privatelink.private_service_connection[0].private_ip_address
}

output "snowflake_dns_zone_id" {
  description = "Resource ID of the Snowflake private DNS zone"
  value       = azurerm_private_dns_zone.snowflake.id
}
