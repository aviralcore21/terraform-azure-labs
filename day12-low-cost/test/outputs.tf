output "resource_group_name" {
  description = "Name of the deployed test Resource Group"
  value       = azurerm_resource_group.test_rg.name
}

output "resource_group_id" {
  description = "Azure Resource Manager ID of the test Resource Group"
  value       = azurerm_resource_group.test_rg.id
}

output "vnet_id" {
  description = "ID of the $0-cost test Virtual Network"
  value       = azurerm_virtual_network.test_vnet.id
}

output "subnet_id" {
  description = "ID of the $0-cost test Subnet"
  value       = azurerm_subnet.test_subnet.id
}

output "nsg_id" {
  description = "ID of the $0-cost test Network Security Group"
  value       = azurerm_network_security_group.test_nsg.id
}
