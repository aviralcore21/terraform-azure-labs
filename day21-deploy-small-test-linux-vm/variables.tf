# ==============================================================================
# INPUT VARIABLES FOR SMALL TEST LINUX VM
# ==============================================================================

variable "resource_group_name" {
  type        = string
  description = "Name of the Resource Group for the test Linux VM stack"
  default     = "rg-day21-linuxvm-test"
}

variable "location" {
  type        = string
  description = "Azure region for deployment"
  default     = "East US"
}

variable "vm_name" {
  type        = string
  description = "Name of the test Ubuntu Linux Virtual Machine"
  default     = "vm-day21-ubuntu-test"
}

variable "vm_size" {
  type        = string
  description = "Azure VM SKU (Standard_B1s is the smallest low-cost burstable size)"
  default     = "Standard_B1s"
}

variable "admin_username" {
  type        = string
  description = "Linux admin username for SSH login"
  default     = "azureuser"
}

variable "ssh_public_key" {
  type        = string
  description = "Optional existing SSH public key; if empty, an ephemeral ED25519 key pair is generated for testing"
  default     = ""
}

variable "allowed_admin_cidr" {
  type        = string
  description = "Trusted admin IP/CIDR allowed to SSH into the VM (replace with your public IP/32 before apply)"
  default     = "203.0.113.10/32"

  validation {
    condition     = var.allowed_admin_cidr != "*" && var.allowed_admin_cidr != "0.0.0.0/0" && can(cidrhost(var.allowed_admin_cidr, 0))
    error_message = "Security guardrail: allowed_admin_cidr must be a valid CIDR and cannot be '*' or '0.0.0.0/0'."
  }
}

variable "tags" {
  type        = map(string)
  description = "Cost-tracking and governance tags"
  default = {
    Day         = "21"
    Topic       = "Linux Virtual Machine"
    Environment = "Test"
    AutoCleanup = "True"
    ManagedBy   = "Terraform"
  }
}
