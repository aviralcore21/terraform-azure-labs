# ==============================================================================
# Day 12: Strictly $0.00/month Azure Test Infrastructure
# ==============================================================================
# Resources included here incur ZERO recurring hourly or storage charges:
# 1. azurerm_resource_group          ($0.00/month)
# 2. azurerm_virtual_network         ($0.00/month without peering/gateways)
# 3. azurerm_subnet                  ($0.00/month)
# 4. azurerm_network_security_group  ($0.00/month)
# ==============================================================================

resource "azurerm_resource_group" "test_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "test_vnet" {
  name                = "vnet-day12-test"
  address_space       = ["10.12.0.0/16"]
  location            = azurerm_resource_group.test_rg.location
  resource_group_name = azurerm_resource_group.test_rg.name
  tags                = var.tags
}

resource "azurerm_subnet" "test_subnet" {
  name                 = "snet-day12-test"
  resource_group_name  = azurerm_resource_group.test_rg.name
  virtual_network_name = azurerm_virtual_network.test_vnet.name
  address_prefixes     = ["10.12.1.0/24"]
}

resource "azurerm_network_security_group" "test_nsg" {
  name                = "nsg-day12-test"
  location            = azurerm_resource_group.test_rg.location
  resource_group_name = azurerm_resource_group.test_rg.name

  security_rule {
    name                       = "DenyAllInboundTest"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = var.tags
}
