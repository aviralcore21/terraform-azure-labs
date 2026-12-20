# ==============================================================================
# INPUT VARIABLES WITH PRODUCTION-GRADE VALIDATION RULES
# ==============================================================================

# 1. Allowlist validation using contains()
variable "environment" {
  type        = string
  description = "Target deployment environment (dev, staging, prod)"
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Invalid environment: must be one of 'dev', 'staging', or 'prod'."
  }
}

# 2. Length + Regex validation for project naming
variable "project_name" {
  type        = string
  description = "Short lowercase project name (3-12 chars, letters/numbers/hyphens)"
  default     = "azlabs"

  validation {
    condition     = length(var.project_name) >= 3 && length(var.project_name) <= 12 && can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "project_name must be 3-12 characters and contain only lowercase letters, numbers, and hyphens."
  }
}

# 3. Azure-specific constraint: Storage Account names (3-24 lowercase alphanumeric, NO hyphens)
variable "storage_account_name" {
  type        = string
  description = "Globally unique Azure Storage Account name (3-24 lowercase letters and digits only)"
  default     = "stazlabsday23dev01"

  validation {
    condition     = length(var.storage_account_name) >= 3 && length(var.storage_account_name) <= 24 && can(regex("^[a-z0-9]+$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 characters using ONLY lowercase letters and numbers (no hyphens or uppercase)."
  }
}

# 4. CIDR syntax + minimum prefix size check (must be /24 or larger, i.e., prefix <= 24)
variable "vnet_cidr" {
  type        = string
  description = "IPv4 CIDR block for the Virtual Network (prefix must be /24 or larger, e.g., /16 or /24)"
  default     = "10.23.0.0/16"

  validation {
    condition     = can(cidrhost(var.vnet_cidr, 0)) && tonumber(split("/", var.vnet_cidr)[1]) <= 24
    error_message = "vnet_cidr must be a valid IPv4 CIDR block with a prefix of /24 or larger (e.g. 10.23.0.0/16)."
  }
}

# 5. Security guardrail: block wildcard internet SSH access
variable "allowed_ssh_cidr" {
  type        = string
  description = "Trusted admin IPv4 CIDR allowed for SSH (never 0.0.0.0/0 or *)"
  default     = "203.0.113.10/32"

  validation {
    condition     = var.allowed_ssh_cidr != "*" && var.allowed_ssh_cidr != "0.0.0.0/0" && can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "Security policy violation: allowed_ssh_cidr must be a valid CIDR and cannot be '*' or '0.0.0.0/0'."
  }
}

# 6. Numeric range + whole integer validation
variable "vm_instance_count" {
  type        = number
  description = "Number of instances to provision (integer between 1 and 5)"
  default     = 1

  validation {
    condition     = var.vm_instance_count >= 1 && var.vm_instance_count <= 5 && floor(var.vm_instance_count) == var.vm_instance_count
    error_message = "vm_instance_count must be a whole integer between 1 and 5."
  }
}

variable "location" {
  type        = string
  description = "Azure region for resources"
  default     = "East US"
}
