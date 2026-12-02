# ==============================================================================
# Day 09: Terraform Validate & Syntax Error Lab
# ==============================================================================

resource "azurerm_resource_group" "validate_rg" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    Day         = "09"
    Topic       = "Terraform Validate"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_virtual_network" "validate_vnet" {
  name                = "vnet-day09-demo"
  address_space       = ["10.90.0.0/16"]
  location            = azurerm_resource_group.validate_rg.location
  resource_group_name = azurerm_resource_group.validate_rg.name

  tags = {
    Day = "09"
  }
}
