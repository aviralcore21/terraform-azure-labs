# ==============================================================================
# Day 17: Creating Subnets Inside a VNet with Programmatic CIDR Planning
# ==============================================================================

locals {
  # Programmatically calculate non-overlapping subnets using cidrsubnet(prefix, newbits, netnum):
  # - /16 + 8 newbits  = /24 (256 total IPs, 251 usable in Azure)
  # - /16 + 9 newbits  = /25 (128 total IPs, 123 usable in Azure)
  # - /16 + 10 newbits = /26 (64 total IPs,  59 usable in Azure)
  frontend_subnet_cidr = cidrsubnet(var.vnet_cidr, 8, 1)   # 10.17.1.0/24
  backend_subnet_cidr  = cidrsubnet(var.vnet_cidr, 8, 2)   # 10.17.2.0/24
  db_subnet_cidr       = cidrsubnet(var.vnet_cidr, 9, 6)   # 10.17.3.0/25
  bastion_subnet_cidr  = cidrsubnet(var.vnet_cidr, 10, 16) # 10.17.4.0/26
}

# 1. Parent Resource Group
resource "azurerm_resource_group" "cidr_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# 2. Parent Virtual Network (Standalone resource - do not mix inline subnet blocks)
resource "azurerm_virtual_network" "cidr_vnet" {
  name                = var.vnet_name
  location            = azurerm_resource_group.cidr_rg.location
  resource_group_name = azurerm_resource_group.cidr_rg.name
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

# 3. Frontend Subnet (/24 -> 251 usable IPs)
resource "azurerm_subnet" "frontend" {
  name                 = "snet-frontend"
  resource_group_name  = azurerm_resource_group.cidr_rg.name
  virtual_network_name = azurerm_virtual_network.cidr_vnet.name
  address_prefixes     = [local.frontend_subnet_cidr]
}

# 4. Backend Subnet (/24 -> 251 usable IPs)
resource "azurerm_subnet" "backend" {
  name                 = "snet-backend"
  resource_group_name  = azurerm_resource_group.cidr_rg.name
  virtual_network_name = azurerm_virtual_network.cidr_vnet.name
  address_prefixes     = [local.backend_subnet_cidr]
}

# 5. Database Subnet (/25 -> 123 usable IPs)
resource "azurerm_subnet" "database" {
  name                 = "snet-database"
  resource_group_name  = azurerm_resource_group.cidr_rg.name
  virtual_network_name = azurerm_virtual_network.cidr_vnet.name
  address_prefixes     = [local.db_subnet_cidr]
}

# 6. AzureBastionSubnet (Must be named 'AzureBastionSubnet' and at least /26)
resource "azurerm_subnet" "bastion" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.cidr_rg.name
  virtual_network_name = azurerm_virtual_network.cidr_vnet.name
  address_prefixes     = [local.bastion_subnet_cidr]
}
