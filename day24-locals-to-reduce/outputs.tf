output "resource_group_name" {
  description = "Standardized Resource Group name derived from locals"
  value       = azurerm_resource_group.rg.name
}

output "storage_account_name" {
  description = "Sanitized Storage Account name derived from locals"
  value       = azurerm_storage_account.sa.name
}

output "storage_replication_type" {
  description = "Environment-driven replication tier selected via local lookup"
  value       = azurerm_storage_account.sa.account_replication_type
}

output "applied_tags" {
  description = "Centralized tags merged once in locals.tf"
  value       = azurerm_resource_group.rg.tags
}
