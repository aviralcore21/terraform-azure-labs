# ==============================================================================
# OUTPUTS FOR AZURE PUBLIC IP
# ==============================================================================

output "public_ip_id" {
  description = "Azure Resource Manager ID of the Public IP"
  value       = azurerm_public_ip.test_pip.id
}

output "public_ip_address" {
  description = "The allocated IPv4 address (immediately populated when allocation_method = Static)"
  value       = azurerm_public_ip.test_pip.ip_address
}

output "public_ip_fqdn" {
  description = "The fully qualified domain name assigned to the Public IP"
  value       = azurerm_public_ip.test_pip.fqdn
}

output "public_ip_sku" {
  description = "Configured SKU of the Public IP"
  value       = azurerm_public_ip.test_pip.sku
}

output "public_ip_allocation_method" {
  description = "Configured allocation method of the Public IP"
  value       = azurerm_public_ip.test_pip.allocation_method
}
