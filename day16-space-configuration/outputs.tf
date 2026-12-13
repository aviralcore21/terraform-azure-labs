# ==============================================================================
# OUTPUTS FOR VIRTUAL NETWORK & SUBNETS
# ==============================================================================

output "vnet_id" {
  description = "Fully qualified Azure Resource Manager ID of the Virtual Network"
  value       = azurerm_virtual_network.core_vnet.id
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = azurerm_virtual_network.core_vnet.name
}

output "vnet_guid" {
  description = "Azure-assigned GUID of the Virtual Network"
  value       = azurerm_virtual_network.core_vnet.guid
}

output "vnet_address_space" {
  description = "CIDR address space(s) configured on the Virtual Network"
  value       = azurerm_virtual_network.core_vnet.address_space
}

output "subnet_ids" {
  description = "Map of subnet names to their Azure Resource Manager IDs"
  value       = { for name, subnet in azurerm_subnet.subnets : name => subnet.id }
}
