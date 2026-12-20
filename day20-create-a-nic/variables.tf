# ==============================================================================
# INPUT VARIABLES FOR NETWORK INTERFACE (NIC) LAB
# ==============================================================================

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure Resource Group"
  default     = "rg-day20-nic-demo"
}

variable "location" {
  type        = string
  description = "Azure region for resources"
  default     = "East US"
}

variable "vnet_cidr" {
  type        = string
  description = "Address space for the Virtual Network"
  default     = "10.20.0.0/16"
}

variable "subnet_cidr" {
  type        = string
  description = "Address prefix for the subnet hosting the NIC"
  default     = "10.20.1.0/24"
}

variable "allowed_admin_cidr" {
  type        = string
  description = "Trusted admin IP/CIDR allowed for SSH (RFC 5737 example by default)"
  default     = "203.0.113.10/32"

  validation {
    condition     = var.allowed_admin_cidr != "*" && var.allowed_admin_cidr != "0.0.0.0/0" && can(cidrhost(var.allowed_admin_cidr, 0))
    error_message = "Security guardrail: allowed_admin_cidr cannot be '*' or '0.0.0.0/0'."
  }
}

variable "attach_public_ip" {
  type        = bool
  description = "Whether to create and bind a Standard Static Public IP to the NIC (false keeps cost at $0.00)"
  default     = false
}

variable "associate_nsg_to_nic" {
  type        = bool
  description = "Optionally associate a dedicated NSG directly to the NIC in addition to the Subnet NSG"
  default     = false
}

variable "tags" {
  type        = map(string)
  description = "Common tags for governance and tracking"
  default = {
    Day         = "20"
    Topic       = "Azure NIC and Associations"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
