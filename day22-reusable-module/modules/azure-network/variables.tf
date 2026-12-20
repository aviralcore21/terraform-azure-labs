# ==============================================================================
# REUSABLE CHILD MODULE: modules/azure-network/variables.tf
# ==============================================================================

variable "environment" {
  type        = string
  description = "Environment identifier (e.g., dev, staging, prod)"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "project_name" {
  type        = string
  description = "Short lowercase project identifier used for standardized naming"
}

variable "location" {
  type        = string
  description = "Azure region for all module resources"
  default     = "East US"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "CIDR block(s) for the Virtual Network"

  validation {
    condition     = length(var.vnet_address_space) > 0 && alltrue([for cidr in var.vnet_address_space : can(cidrhost(cidr, 0))])
    error_message = "vnet_address_space must contain valid IPv4 CIDR blocks."
  }
}

variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
  description = "Map of subnet names to CIDR prefix objects"
}

variable "enable_nsg" {
  type        = bool
  description = "Whether to create a default Network Security Group and associate it with all subnets"
  default     = true
}

variable "tags" {
  type        = map(string)
  description = "Additional tags merged with module-standard tags"
  default     = {}
}
