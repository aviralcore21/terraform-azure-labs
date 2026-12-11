output "resource_group_name" {
  description = "Name of the Resource Group"
  value       = azurerm_resource_group.teardown_rg.name
}

output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.teardown_vnet.id
}

output "subnet_id" {
  description = "ID of the Subnet"
  value       = azurerm_subnet.teardown_subnet.id
}

output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.teardown_nsg.id
}
