# ==============================================================================
# REUSABLE CHILD MODULE: modules/azure-network/main.tf
# ==============================================================================
# NOTE: Reusable child modules must NEVER declare a 'provider "azurerm" {}'
# block. Providers are inherited from the calling root module.
# ==============================================================================

locals {
  region_slug = replace(lower(var.location), " ", "")
  name_prefix = "${var.project_name}-${var.environment}-${local.region_slug}"

  merged_tags = merge(
    {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform-Module"
    },
    var.tags
  )
}

resource "azurerm_resource_group" "this" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.merged_tags
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${local.name_prefix}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = var.vnet_address_space
  tags                = local.merged_tags
}

resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = "snet-${var.environment}-${each.key}"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = each.value.address_prefixes
}

resource "azurerm_network_security_group" "this" {
  count = var.enable_nsg ? 1 : 0

  name                = "nsg-${local.name_prefix}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.merged_tags
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.enable_nsg ? azurerm_subnet.this : {}

  subnet_id                 = each.value.id
  network_security_group_id = azurerm_network_security_group.this[0].id
}
