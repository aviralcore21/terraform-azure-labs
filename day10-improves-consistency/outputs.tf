output "resource_group_id" {
  description = "ID of the Resource Group"
  value       = azurerm_resource_group.fmt_rg.id
}

output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.fmt_vnet.id
}
