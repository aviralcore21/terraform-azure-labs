# ==============================================================================
# INPUT VARIABLES FOR AZURE VIRTUAL NETWORK (VNET)
# ==============================================================================

variable "resource_group_name" {
  type        = string
  description = "Name of the Resource Group hosting the Virtual Network"
  default     = "rg-day16-vnet-demo"
}

variable "location" {
  type        = string
  description = "Azure region for the Virtual Network"
  default     = "East US"
}

variable "vnet_name" {
  type        = string
  description = "Name of the Azure Virtual Network"
  default     = "vnet-day16-core"
}

variable "address_space" {
  type        = list(string)
  description = "List of CIDR address spaces allocated to the Virtual Network"
  default     = ["10.16.0.0/16"]

  validation {
    condition     = length(var.address_space) > 0 && alltrue([for cidr in var.address_space : can(cidrhost(cidr, 0))])
    error_message = "address_space must contain one or more valid IPv4 CIDR blocks (e.g., 10.16.0.0/16)."
  }
}

variable "dns_servers" {
  type        = list(string)
  description = "Optional list of custom DNS server IPs (empty uses Azure-provided DNS)"
  default     = []
}

variable "subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
  description = "Map of subnets to carve out of the VNet address space"
  default = {
    snet-web = {
      address_prefixes = ["10.16.1.0/24"]
    }
    snet-app = {
      address_prefixes = ["10.16.2.0/24"]
    }
    snet-data = {
      address_prefixes = ["10.16.3.0/24"]
    }
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to the Resource Group and Virtual Network"
  default = {
    Day         = "16"
    Topic       = "Azure Virtual Network"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
