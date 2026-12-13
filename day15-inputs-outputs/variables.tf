# ==============================================================================
# INPUT VARIABLES
# ==============================================================================

variable "project_name" {
  type        = string
  description = "Short lowercase project identifier used in resource naming"
  default     = "azlabs"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name must contain only lowercase letters, numbers, and hyphens."
  }
}

variable "environment" {
  type        = string
  description = "Deployment environment (dev, staging, prod)"
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "location" {
  type        = string
  description = "Azure region where the Resource Group will be created"
  default     = "East US"

  validation {
    condition     = contains(["East US", "East US 2", "West US", "West Europe", "Central India"], var.location)
    error_message = "location must be one of: East US, East US 2, West US, West Europe, Central India."
  }
}

variable "managed_by" {
  type        = string
  description = "Tool or team managing this infrastructure"
  default     = "Terraform"
}

variable "extra_tags" {
  type        = map(string)
  description = "Optional custom tags merged with standard governance tags"
  default     = {}
}
