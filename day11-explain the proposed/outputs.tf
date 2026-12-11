output "resource_group_id" {
  description = "Azure Resource Manager ID of the Resource Group"
  value       = azurerm_resource_group.plan_rg.id
}

output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.plan_vnet.id
}

output "subnet_id" {
  description = "ID of the Web Subnet"
  value       = azurerm_subnet.plan_subnet.id
}

output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.plan_nsg.id
}
