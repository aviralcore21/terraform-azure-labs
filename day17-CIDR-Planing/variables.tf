# ==============================================================================
# INPUT VARIABLES FOR SUBNET & CIDR PLANNING LAB
# ==============================================================================

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure Resource Group"
  default     = "rg-day17-cidr-demo"
}

variable "location" {
  type        = string
  description = "Azure region for resources"
  default     = "East US"
}

variable "vnet_name" {
  type        = string
  description = "Name of the parent Virtual Network"
  default     = "vnet-day17-cidr"
}

variable "vnet_cidr" {
  type        = string
  description = "Parent /16 IPv4 CIDR block for the Virtual Network"
  default     = "10.17.0.0/16"

  validation {
    condition     = can(cidrhost(var.vnet_cidr, 0))
    error_message = "vnet_cidr must be a valid IPv4 CIDR block (e.g., 10.17.0.0/16)."
  }
}

variable "tags" {
  type        = map(string)
  description = "Common tags for governance and tracking"
  default = {
    Day         = "17"
    Topic       = "Subnets and CIDR Planning"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
