# ==============================================================================
# Day 19: Azure Public IP Configuration (Standard SKU + Static Allocation)
# ==============================================================================

resource "azurerm_resource_group" "pip_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_public_ip" "test_pip" {
  name                    = var.public_ip_name
  resource_group_name     = azurerm_resource_group.pip_rg.name
  location                = azurerm_resource_group.pip_rg.location
  sku                     = var.sku
  sku_tier                = "Regional"
  allocation_method       = var.allocation_method
  ip_version              = "IPv4"
  domain_name_label       = var.domain_name_label
  idle_timeout_in_minutes = 4
  zones                   = var.sku == "Standard" ? var.zones : null

  tags = var.tags

  lifecycle {
    precondition {
      condition     = !(var.sku == "Standard" && var.allocation_method != "Static")
      error_message = "Azure Standard SKU Public IPs strictly require allocation_method = 'Static'."
    }
  }
}
