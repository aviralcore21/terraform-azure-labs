# ==============================================================================
# OUTPUTS
# ==============================================================================

output "nsg_id" {
  description = "Azure Resource Manager ID of the Network Security Group"
  value       = azurerm_network_security_group.app_nsg.id
}

output "nsg_name" {
  description = "Name of the Network Security Group"
  value       = azurerm_network_security_group.app_nsg.name
}

output "protected_subnet_id" {
  description = "ID of the subnet protected by the NSG"
  value       = azurerm_subnet.app_subnet.id
}

output "nsg_association_id" {
  description = "ID of the Subnet-NSG association"
  value       = azurerm_subnet_network_security_group_association.app_nsg_assoc.id
}
