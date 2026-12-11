# ==============================================================================
# Day 13: Test Resources for Safe Teardown & Cleanup Verification
# ==============================================================================
# Reverse Dependency Order on 'terraform destroy':
#   1. azurerm_subnet.teardown_subnet       (destroyed first)
#   2. azurerm_virtual_network.teardown_vnet & azurerm_network_security_group.teardown_nsg
#   3. azurerm_resource_group.teardown_rg   (destroyed last)
# ==============================================================================

resource "azurerm_resource_group" "teardown_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags

  # Note: Set prevent_destroy = true on critical production resources (e.g., databases)
  # to block accidental deletion via 'terraform destroy'.
  lifecycle {
    prevent_destroy = false
  }
}

resource "azurerm_virtual_network" "teardown_vnet" {
  name                = "vnet-day13-test"
  address_space       = ["10.13.0.0/16"]
  location            = azurerm_resource_group.teardown_rg.location
  resource_group_name = azurerm_resource_group.teardown_rg.name
  tags                = var.tags
}

resource "azurerm_subnet" "teardown_subnet" {
  name                 = "snet-day13-test"
  resource_group_name  = azurerm_resource_group.teardown_rg.name
  virtual_network_name = azurerm_virtual_network.teardown_vnet.name
  address_prefixes     = ["10.13.1.0/24"]
}

resource "azurerm_network_security_group" "teardown_nsg" {
  name                = "nsg-day13-test"
  location            = azurerm_resource_group.teardown_rg.location
  resource_group_name = azurerm_resource_group.teardown_rg.name
  tags                = var.tags
}
