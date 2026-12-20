# ==============================================================================
# INPUT VARIABLES FOR AZURE PUBLIC IP LAB
# ==============================================================================

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure Resource Group"
  default     = "rg-day19-pip-demo"
}

variable "location" {
  type        = string
  description = "Azure region for the Public IP"
  default     = "East US"
}

variable "public_ip_name" {
  type        = string
  description = "Name of the test Public IP resource"
  default     = "pip-day19-test"
}

variable "sku" {
  type        = string
  description = "SKU of the Public IP (Standard is recommended; Basic was retired by Microsoft)"
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Basic"], var.sku)
    error_message = "sku must be either 'Standard' (recommended) or 'Basic'."
  }
}

variable "allocation_method" {
  type        = string
  description = "IP allocation method (Static is required for Standard SKU)"
  default     = "Static"

  validation {
    condition     = contains(["Static", "Dynamic"], var.allocation_method)
    error_message = "allocation_method must be either 'Static' or 'Dynamic'."
  }
}

variable "domain_name_label" {
  type        = string
  description = "Globally unique DNS label per Azure region (<label>.<region>.cloudapp.azure.com)"
  default     = "day19-test-pip-azlabs"
}

variable "zones" {
  type        = list(string)
  description = "Availability Zones for Standard SKU Public IP (zone-redundant across 1, 2, 3)"
  default     = ["1", "2", "3"]
}

variable "tags" {
  type        = map(string)
  description = "Cost-tracking and governance tags"
  default = {
    Day         = "19"
    Topic       = "Azure Public IP"
    Environment = "Test"
    ManagedBy   = "Terraform"
  }
}
