variable "resource_group_name" {
  type        = string
  description = "Name of the Azure Resource Group"
  default     = "rg-day10-fmt-demo"
}

variable "location" {
  type        = string
  description = "Azure region for deployment"
  default     = "East US"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "dev"
}
