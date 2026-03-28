terraform {
  required_version = ">= 1.6.0"

  required_providers {
    snowflake = {
      source  = "Snowflake-Labs/snowflake"
      version = "~> 0.87"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.85"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-snowflake-devops-state"
    storage_account_name = "stsnowdevopstfstate"
    container_name       = "tfstate"
    key                  = "dev/terraform.tfstate"
  }
}

provider "snowflake" {
  account  = var.snowflake_account
  username = var.snowflake_username
  # Key-pair auth — private key fetched from Azure Key Vault at runtime
  private_key_passphrase = var.snowflake_private_key_passphrase
  role      = "SYSADMIN"
  warehouse = "DEPLOYMENT_WH"
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
  }
  subscription_id = var.azure_subscription_id
}

locals {
  environment = "dev"
  tags = {
    Environment = local.environment
    Project     = "snowflake-devops-poc"
    ManagedBy   = "Terraform"
    Owner       = "DataEngineering"
    CostCenter  = "DE-001"
  }
}

# ─── Snowflake Resources ────────────────────────────────────────────────────
module "snowflake" {
  source = "../../modules/snowflake"

  environment             = local.environment
  raw_database_name       = "DEV_RAW_DB"
  analytics_database_name = "DEV_ANALYTICS_DB"
  dev_database_name       = "DEV_SANDBOX_DB"
  etl_warehouse_name      = "DEV_ETL_WH"
  analytics_warehouse_name = "DEV_ANALYTICS_WH"
  dbt_warehouse_name      = "DEV_DBT_WH"
  etl_warehouse_size      = "XSMALL"
  analytics_warehouse_size = "XSMALL"
  data_retention_days     = 1
  etl_credit_quota        = 20
  analytics_credit_quota  = 10
}

# ─── Azure Key Vault ────────────────────────────────────────────────────────
module "keyvault" {
  source = "../../modules/azure_keyvault"

  key_vault_name                     = "kv-snow-devops-dev"
  location                           = var.azure_location
  resource_group_name                = var.resource_group_name
  tenant_id                          = var.azure_tenant_id
  devops_service_principal_object_id = var.devops_sp_object_id
  app_service_principal_object_id    = var.app_sp_object_id
  snowflake_account                  = var.snowflake_account
  snowflake_username                 = var.snowflake_username
  snowflake_private_key_pem          = var.snowflake_private_key_pem
  snowflake_etl_password             = var.snowflake_etl_password
  log_analytics_workspace_id         = var.log_analytics_workspace_id
  tags                               = local.tags
}
