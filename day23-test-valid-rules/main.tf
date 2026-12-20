# ==============================================================================
# Day 23: Resources Consuming Validated Input Variables
# ==============================================================================

resource "azurerm_resource_group" "val_rg" {
  name     = "rg-${var.project_name}-${var.environment}-day23"
  location = var.location

  tags = {
    Day         = "23"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "azurerm_virtual_network" "val_vnet" {
  name                = "vnet-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.val_rg.location
  resource_group_name = azurerm_resource_group.val_rg.name
  address_space       = [var.vnet_cidr]
}

resource "azurerm_network_security_group" "val_nsg" {
  name                = "nsg-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.val_rg.location
  resource_group_name = azurerm_resource_group.val_rg.name

  security_rule {
    name                       = "AllowTrustedSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allowed_ssh_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_storage_account" "val_sa" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.val_rg.name
  location                 = azurerm_resource_group.val_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}
