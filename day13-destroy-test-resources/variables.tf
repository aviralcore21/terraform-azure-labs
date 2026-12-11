variable "resource_group_name" {
  type        = string
  description = "Name of the test Resource Group to deploy and safely tear down"
  default     = "rg-day13-teardown-test"
}

variable "location" {
  type        = string
  description = "Azure region for test resources"
  default     = "East US"
}

variable "tags" {
  type        = map(string)
  description = "Resource tags for tracking temporary test infrastructure"
  default = {
    Day         = "13"
    Topic       = "Safe Teardown"
    Environment = "Test"
    AutoCleanup = "True"
    ManagedBy   = "Terraform"
  }
}
