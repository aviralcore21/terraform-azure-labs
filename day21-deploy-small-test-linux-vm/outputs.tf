# ==============================================================================
# OUTPUTS FOR TEST LINUX VIRTUAL MACHINE
# ==============================================================================

output "vm_id" {
  description = "Azure Resource Manager ID of the Linux VM"
  value       = azurerm_linux_virtual_machine.test_vm.id
}

output "vm_name" {
  description = "Name of the Linux VM"
  value       = azurerm_linux_virtual_machine.test_vm.name
}

output "vm_private_ip" {
  description = "Private IP address assigned inside the subnet"
  value       = azurerm_linux_virtual_machine.test_vm.private_ip_address
}

output "vm_public_ip" {
  description = "Public IPv4 address for SSH access"
  value       = azurerm_public_ip.vm_pip.ip_address
}

output "ssh_command" {
  description = "Ready-to-use SSH command (if using your own SSH key or saved generated key)"
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.vm_pip.ip_address}"
}

output "generated_private_key_pem" {
  description = "Generated ephemeral SSH private key (null if custom ssh_public_key was supplied)"
  value       = var.ssh_public_key == "" ? tls_private_key.ssh[0].private_key_openssh : null
  sensitive   = true
}
