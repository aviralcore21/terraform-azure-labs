# ==============================================================================
# INPUT VARIABLES (Minimal external inputs supplied by callers)
# ==============================================================================

variable "project_name" {
  type        = string
  description = "Short project identifier"
  default     = "az-labs"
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
  description = "Azure region for resources"
  default     = "East US"
}

variable "vnet_cidr" {
  type        = string
  description = "Base /16 CIDR block for the Virtual Network"
  default     = "10.24.0.0/16"
}

variable "extra_tags" {
  type        = map(string)
  description = "Optional caller-supplied tags merged with standard governance tags"
  default     = {}
}
