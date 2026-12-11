# ==============================================================================
# Day 14: Understanding Terraform State & Sensitivity
# ==============================================================================
# NOTE: Marking a variable or output as 'sensitive = true' hides it from CLI
# terminal output, BUT Terraform STILL stores the raw value in plaintext inside
# terraform.tfstate! Never commit .tfstate files to Git.
# ==============================================================================

variable "demo_admin_password" {
  type        = string
  description = "Example sensitive variable demonstrating why state files are sensitive"
  sensitive   = true
  default     = "ExampleOnly-DoNotUseInProd!"
}

resource "azurerm_resource_group" "state_rg" {
  name     = "rg-day14-state-demo"
  location = "East US"

  tags = {
    Day         = "14"
    Topic       = "Terraform State"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}

output "resource_group_id" {
  description = "Tracked in terraform.tfstate under 'outputs'"
  value       = azurerm_resource_group.state_rg.id
}

output "sensitive_password_output" {
  description = "Masked in CLI (<sensitive>), but stored in plaintext inside terraform.tfstate"
  value       = var.demo_admin_password
  sensitive   = true
}
