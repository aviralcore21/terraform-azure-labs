# ==============================================================================
# OUTPUT VALUES
# ==============================================================================

output "resource_group_id" {
  description = "The fully qualified Azure Resource Manager ID of the Resource Group"
  value       = azurerm_resource_group.main.id
}

output "resource_group_name" {
  description = "The generated name of the Azure Resource Group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "The Azure region where the Resource Group resides"
  value       = azurerm_resource_group.main.location
}

output "resource_group_tags" {
  description = "The complete set of tags applied to the Resource Group"
  value       = azurerm_resource_group.main.tags
}
