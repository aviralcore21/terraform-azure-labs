# ==============================================================================
# OUTPUTS: DISPLAY COMPUTED SUBNET CIDRs & RESOURCE IDs
# ==============================================================================

output "vnet_address_space" {
  description = "Parent VNet CIDR block"
  value       = azurerm_virtual_network.cidr_vnet.address_space
}

output "computed_subnet_cidrs" {
  description = "Map of subnet names to their cidrsubnet()-calculated CIDR prefixes"
  value = {
    snet_frontend      = azurerm_subnet.frontend.address_prefixes[0]
    snet_backend       = azurerm_subnet.backend.address_prefixes[0]
    snet_database      = azurerm_subnet.database.address_prefixes[0]
    AzureBastionSubnet = azurerm_subnet.bastion.address_prefixes[0]
  }
}

output "subnet_ids" {
  description = "Azure Resource Manager IDs for all created subnets"
  value = {
    snet_frontend      = azurerm_subnet.frontend.id
    snet_backend       = azurerm_subnet.backend.id
    snet_database      = azurerm_subnet.database.id
    AzureBastionSubnet = azurerm_subnet.bastion.id
  }
}
