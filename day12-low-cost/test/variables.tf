variable "resource_group_name" {
  type        = string
  description = "Name of the $0-cost test Azure Resource Group"
  default     = "rg-day12-zero-cost-test"
}

variable "location" {
  type        = string
  description = "Azure region for test deployment"
  default     = "East US"
}

variable "tags" {
  type        = map(string)
  description = "Cost-tracking and governance tags"
  default = {
    Day         = "12"
    Topic       = "Low-Cost Test Deployment"
    CostTier    = "Zero-Cost"
    Environment = "Test"
    ManagedBy   = "Terraform"
  }
}
