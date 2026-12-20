# ==============================================================================
# INPUT VARIABLES FOR NETWORK SECURITY GROUP (NSG) LAB
# ==============================================================================

variable "resource_group_name" {
  type        = string
  description = "Name of the Resource Group hosting the NSG and network"
  default     = "rg-day18-nsg-demo"
}

variable "location" {
  type        = string
  description = "Azure region for deployment"
  default     = "East US"
}

variable "vnet_cidr" {
  type        = string
  description = "Address space for the Virtual Network"
  default     = "10.18.0.0/16"
}

variable "subnet_cidr" {
  type        = string
  description = "Address prefix for the protected application subnet"
  default     = "10.18.1.0/24"
}

variable "allowed_admin_cidr" {
  type        = string
  description = "Trusted single IP or corporate CIDR allowed for SSH management (uses RFC 5737 documentation IP by default)"
  default     = "203.0.113.10/32"

  validation {
    condition     = var.allowed_admin_cidr != "*" && var.allowed_admin_cidr != "0.0.0.0/0" && can(cidrhost(var.allowed_admin_cidr, 0))
    error_message = "Security guardrail: allowed_admin_cidr must be a valid IPv4 CIDR and must NOT be '*' or '0.0.0.0/0'."
  }
}

variable "tags" {
  type        = map(string)
  description = "Resource tags for tracking and governance"
  default = {
    Day         = "18"
    Topic       = "Network Security Groups"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
