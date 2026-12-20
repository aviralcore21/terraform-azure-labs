# ==============================================================================
# REUSABLE CHILD MODULE: modules/azure-network/outputs.tf
# ==============================================================================

output "resource_group_name" {
  description = "Name of the provisioned Resource Group"
  value       = azurerm_resource_group.this.name
}

output "resource_group_id" {
  description = "ID of the provisioned Resource Group"
  value       = azurerm_resource_group.this.id
}

output "vnet_id" {
  description = "ID of the provisioned Virtual Network"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the provisioned Virtual Network"
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map of subnet logical names to their Azure Resource Manager IDs"
  value       = { for k, snet in azurerm_subnet.this : k => snet.id }
}

output "nsg_id" {
  description = "ID of the Network Security Group (null if enable_nsg is false)"
  value       = var.enable_nsg ? azurerm_network_security_group.this[0].id : null
}
