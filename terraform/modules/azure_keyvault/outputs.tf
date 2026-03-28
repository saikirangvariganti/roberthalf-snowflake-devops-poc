output "key_vault_id" {
  description = "Resource ID of the Key Vault"
  value       = azurerm_key_vault.snowflake_secrets.id
}

output "key_vault_uri" {
  description = "URI of the Key Vault for secret references"
  value       = azurerm_key_vault.snowflake_secrets.vault_uri
}

output "key_vault_name" {
  description = "Name of the Key Vault"
  value       = azurerm_key_vault.snowflake_secrets.name
}

output "snowflake_account_secret_id" {
  description = "Resource ID of the snowflake-account secret"
  value       = azurerm_key_vault_secret.snowflake_account.id
}

output "snowflake_private_key_secret_id" {
  description = "Resource ID of the snowflake-private-key secret"
  value       = azurerm_key_vault_secret.snowflake_private_key.id
  sensitive   = true
}
