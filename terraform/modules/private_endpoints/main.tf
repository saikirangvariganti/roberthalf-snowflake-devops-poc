terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.85"
    }
  }
}

# ─── Private Endpoint for Snowflake via Azure Private Link ──────────────────
# Snowflake supports Azure Private Link for secure connectivity
# without traversing the public internet.

resource "azurerm_private_endpoint" "snowflake_privatelink" {
  name                = "${var.prefix}-snowflake-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                              = "${var.prefix}-snowflake-psc"
    private_connection_resource_alias = var.snowflake_privatelink_service_alias
    is_manual_connection              = true
    request_message                   = "Requesting Snowflake Private Link connection for ${var.environment} environment"
  }

  private_dns_zone_group {
    name                 = "snowflake-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.snowflake.id]
  }

  tags = var.tags
}

# ─── Private DNS Zone for Snowflake ────────────────────────────────────────
resource "azurerm_private_dns_zone" "snowflake" {
  name                = "privatelink.snowflakecomputing.com"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "snowflake" {
  name                  = "${var.prefix}-snowflake-dns-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.snowflake.name
  virtual_network_id    = var.virtual_network_id
  registration_enabled  = false
  tags                  = var.tags
}

# ─── Private Endpoint for Key Vault ─────────────────────────────────────────
resource "azurerm_private_endpoint" "keyvault" {
  name                = "${var.prefix}-keyvault-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.prefix}-keyvault-psc"
    private_connection_resource_id = var.key_vault_id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "keyvault-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.keyvault.id]
  }

  tags = var.tags
}

resource "azurerm_private_dns_zone" "keyvault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "keyvault" {
  name                  = "${var.prefix}-keyvault-dns-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.keyvault.name
  virtual_network_id    = var.virtual_network_id
  registration_enabled  = false
  tags                  = var.tags
}

# ─── Network Security Group for Private Endpoint Subnet ─────────────────────
resource "azurerm_network_security_group" "private_endpoints" {
  name                = "${var.prefix}-pe-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "AllowSnowflakeHTTPS"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllOutbound"
    priority                   = 4096
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = var.tags
}
