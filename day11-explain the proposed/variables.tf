variable "resource_group_name" {
  type        = string
  description = "Base name for the Azure Resource Group"
  default     = "rg-day11-plan-demo"
}

variable "location" {
  type        = string
  description = "Azure region for deployment"
  default     = "East US"
}

variable "environment" {
  type        = string
  description = "Deployment environment"
  default     = "dev"
}

variable "tags" {
  type        = map(string)
  description = "Common tags applied to resources"
  default = {
    Day         = "11"
    Topic       = "Terraform Plan"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
