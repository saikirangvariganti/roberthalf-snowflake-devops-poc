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
    key                  = "prod/terraform.tfstate"
  }
}

provider "snowflake" {
  account  = var.snowflake_account
  username = var.snowflake_username
  private_key_passphrase = var.snowflake_private_key_passphrase
  role      = "SYSADMIN"
  warehouse = "DEPLOYMENT_WH"
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = false
    }
  }
  subscription_id = var.azure_subscription_id
}

locals {
  environment = "prod"
  tags = {
    Environment = local.environment
    Project     = "snowflake-devops-poc"
    ManagedBy   = "Terraform"
    Owner       = "DataEngineering"
    CostCenter  = "DE-001"
    Criticality = "High"
  }
}

module "snowflake" {
  source = "../../modules/snowflake"

  environment              = local.environment
  raw_database_name        = "PROD_RAW_DB"
  analytics_database_name  = "PROD_ANALYTICS_DB"
  dev_database_name        = "PROD_DEV_DB"
  etl_warehouse_name       = "PROD_ETL_WH"
  analytics_warehouse_name = "PROD_ANALYTICS_WH"
  dbt_warehouse_name       = "PROD_DBT_WH"
  etl_warehouse_size       = "MEDIUM"
  analytics_warehouse_size = "SMALL"
  data_retention_days      = 14
  etl_credit_quota         = 500
  analytics_credit_quota   = 200
  resource_monitor_notify_users = var.resource_monitor_notify_users
}

module "keyvault" {
  source = "../../modules/azure_keyvault"

  key_vault_name                     = "kv-snow-devops-prod"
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
  allowed_subnet_ids                 = var.allowed_subnet_ids
  tags                               = local.tags
}

module "private_endpoints" {
  source = "../../modules/private_endpoints"

  prefix                              = "rh-snow-devops-prod"
  environment                         = local.environment
  location                            = var.azure_location
  resource_group_name                 = var.resource_group_name
  virtual_network_id                  = var.virtual_network_id
  private_endpoint_subnet_id          = var.private_endpoint_subnet_id
  snowflake_privatelink_service_alias = var.snowflake_privatelink_service_alias
  key_vault_id                        = module.keyvault.key_vault_id
  tags                                = local.tags
}
