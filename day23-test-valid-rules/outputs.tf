output "resource_group_name" {
  description = "Validated Resource Group name"
  value       = azurerm_resource_group.val_rg.name
}

output "vnet_address_space" {
  description = "Validated VNet CIDR address space"
  value       = azurerm_virtual_network.val_vnet.address_space
}

output "storage_account_name" {
  description = "Validated Storage Account name"
  value       = azurerm_storage_account.val_sa.name
}
