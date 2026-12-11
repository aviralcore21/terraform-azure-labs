# ==============================================================================
# Day 11: Terraform Plan & Proposed Changes Lab
# ==============================================================================

resource "azurerm_resource_group" "plan_rg" {
  name     = "${var.resource_group_name}-${var.environment}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "plan_vnet" {
  name                = "vnet-day11-${var.environment}"
  address_space       = ["10.11.0.0/16"]
  location            = azurerm_resource_group.plan_rg.location
  resource_group_name = azurerm_resource_group.plan_rg.name
  tags                = var.tags
}

resource "azurerm_subnet" "plan_subnet" {
  name                 = "snet-day11-web"
  resource_group_name  = azurerm_resource_group.plan_rg.name
  virtual_network_name = azurerm_virtual_network.plan_vnet.name
  address_prefixes     = ["10.11.1.0/24"]
}

resource "azurerm_network_security_group" "plan_nsg" {
  name                = "nsg-day11-${var.environment}"
  location            = azurerm_resource_group.plan_rg.location
  resource_group_name = azurerm_resource_group.plan_rg.name

  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = var.tags
}
