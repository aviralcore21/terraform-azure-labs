# ==============================================================================
# OUTPUTS
# ==============================================================================

output "nic_id" {
  description = "Azure Resource Manager ID of the Network Interface"
  value       = azurerm_network_interface.vm_nic.id
}

output "nic_name" {
  description = "Name of the Network Interface"
  value       = azurerm_network_interface.vm_nic.name
}

output "nic_private_ip_address" {
  description = "Private IPv4 address assigned to the NIC from the subnet"
  value       = azurerm_network_interface.vm_nic.private_ip_address
}

output "subnet_id" {
  description = "ID of the Subnet associated with the NIC"
  value       = azurerm_subnet.nic_subnet.id
}

output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.nic_nsg.id
}

output "subnet_nsg_association_id" {
  description = "ID of the Subnet-NSG association"
  value       = azurerm_subnet_network_security_group_association.subnet_nsg.id
}

output "nic_nsg_association_id" {
  description = "ID of the optional NIC-NSG association (null if associate_nsg_to_nic is false)"
  value       = var.associate_nsg_to_nic ? azurerm_network_interface_security_group_association.nic_nsg[0].id : null
}
