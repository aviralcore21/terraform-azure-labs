# ==============================================================================
# Day 10: Terraform Formatting & Consistency Lab
# ==============================================================================

resource "azurerm_resource_group" "fmt_rg" {
  name     = "${var.resource_group_name}-${var.environment}"
  location = var.location

  tags = {
    Day         = "10"
    Topic       = "Terraform Formatting"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_virtual_network" "fmt_vnet" {
  name                = "vnet-day10-${var.environment}"
  address_space       = ["10.100.0.0/16"]
  location            = azurerm_resource_group.fmt_rg.location
  resource_group_name = azurerm_resource_group.fmt_rg.name

  tags = {
    Day         = "10"
    Consistency = "Enforced"
  }
}
