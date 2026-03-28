terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.85"
    }
  }
}

# ─── Azure Key Vault for Snowflake Credentials ──────────────────────────────
resource "azurerm_key_vault" "snowflake_secrets" {
  name                       = var.key_vault_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  network_acls {
    bypass         = "AzureServices"
    default_action = "Deny"
    ip_rules       = var.allowed_ip_ranges
    virtual_network_subnet_ids = var.allowed_subnet_ids
  }

  tags = var.tags
}

# ─── Access Policies ────────────────────────────────────────────────────────
resource "azurerm_key_vault_access_policy" "devops_pipeline" {
  key_vault_id = azurerm_key_vault.snowflake_secrets.id
  tenant_id    = var.tenant_id
  object_id    = var.devops_service_principal_object_id

  secret_permissions = [
    "Get",
    "List",
    "Set",
    "Delete",
    "Recover",
    "Backup",
    "Restore",
  ]

  key_permissions = [
    "Get",
    "List",
    "Create",
    "Update",
  ]
}

resource "azurerm_key_vault_access_policy" "app_service" {
  key_vault_id = azurerm_key_vault.snowflake_secrets.id
  tenant_id    = var.tenant_id
  object_id    = var.app_service_principal_object_id

  secret_permissions = [
    "Get",
    "List",
  ]
}

# ─── Snowflake Secrets ──────────────────────────────────────────────────────
resource "azurerm_key_vault_secret" "snowflake_account" {
  name         = "snowflake-account"
  value        = var.snowflake_account
  key_vault_id = azurerm_key_vault.snowflake_secrets.id
  content_type = "text/plain"

  tags = merge(var.tags, { purpose = "snowflake-connectivity" })
}

resource "azurerm_key_vault_secret" "snowflake_username" {
  name         = "snowflake-username"
  value        = var.snowflake_username
  key_vault_id = azurerm_key_vault.snowflake_secrets.id
  content_type = "text/plain"
}

resource "azurerm_key_vault_secret" "snowflake_private_key" {
  name         = "snowflake-private-key"
  value        = var.snowflake_private_key_pem
  key_vault_id = azurerm_key_vault.snowflake_secrets.id
  content_type = "application/x-pem-file"

  tags = merge(var.tags, { purpose = "snowflake-auth", rotation = "annual" })
}

resource "azurerm_key_vault_secret" "snowflake_etl_password" {
  name         = "snowflake-etl-password"
  value        = var.snowflake_etl_password
  key_vault_id = azurerm_key_vault.snowflake_secrets.id
  content_type = "text/plain"

  tags = merge(var.tags, { purpose = "snowflake-etl-auth" })
}

# ─── Diagnostic Settings ────────────────────────────────────────────────────
resource "azurerm_monitor_diagnostic_setting" "keyvault_audit" {
  name                       = "${var.key_vault_name}-audit"
  target_resource_id         = azurerm_key_vault.snowflake_secrets.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "AuditEvent"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}
