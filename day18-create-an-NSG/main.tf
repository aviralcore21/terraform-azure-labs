# ==============================================================================
# Day 18: Azure Network Security Group (NSG) & Safe Inbound/Outbound Rules
# ==============================================================================

# 1. Resource Group
resource "azurerm_resource_group" "nsg_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# 2. Virtual Network & Protected Subnet
resource "azurerm_virtual_network" "nsg_vnet" {
  name                = "vnet-day18-nsg"
  location            = azurerm_resource_group.nsg_rg.location
  resource_group_name = azurerm_resource_group.nsg_rg.name
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "app_subnet" {
  name                 = "snet-day18-app"
  resource_group_name  = azurerm_resource_group.nsg_rg.name
  virtual_network_name = azurerm_virtual_network.nsg_vnet.name
  address_prefixes     = [var.subnet_cidr]
}

# 3. Network Security Group (NSG)
resource "azurerm_network_security_group" "app_nsg" {
  name                = "nsg-day18-app"
  location            = azurerm_resource_group.nsg_rg.location
  resource_group_name = azurerm_resource_group.nsg_rg.name
  tags                = var.tags
}

# ------------------------------------------------------------------------------
# SAFE INBOUND RULES
# ------------------------------------------------------------------------------

# Rule 1: Allow encrypted HTTPS (443) traffic to the app subnet
resource "azurerm_network_security_rule" "allow_https_inbound" {
  name                        = "AllowHTTPSInbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "Internet"
  destination_address_prefix  = var.subnet_cidr
  resource_group_name         = azurerm_resource_group.nsg_rg.name
  network_security_group_name = azurerm_network_security_group.app_nsg.name
  description                 = "Allow inbound HTTPS (TCP 443) from the Internet to the app subnet"
}

# Rule 2: Allow SSH (22) ONLY from a specific trusted admin IP/CIDR (never 0.0.0.0/0!)
resource "azurerm_network_security_rule" "allow_ssh_trusted_ip" {
  name                        = "AllowSSHFromTrustedAdmin"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.allowed_admin_cidr
  destination_address_prefix  = var.subnet_cidr
  resource_group_name         = azurerm_resource_group.nsg_rg.name
  network_security_group_name = azurerm_network_security_group.app_nsg.name
  description                 = "Least-privilege SSH access restricted strictly to trusted admin CIDR"
}

# ------------------------------------------------------------------------------
# SAFE OUTBOUND RULES
# ------------------------------------------------------------------------------

# Rule 3: Allow outbound HTTPS specifically to Azure Storage Service Tag
resource "azurerm_network_security_rule" "allow_azure_storage_outbound" {
  name                        = "AllowAzureStorageOutbound"
  priority                    = 100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = var.subnet_cidr
  destination_address_prefix  = "Storage"
  resource_group_name         = azurerm_resource_group.nsg_rg.name
  network_security_group_name = azurerm_network_security_group.app_nsg.name
  description                 = "Allow outbound HTTPS to Azure Storage using Service Tag"
}

# Rule 4: Explicitly deny general outbound Internet traffic (overrides default AllowInternetOutBound 65001)
resource "azurerm_network_security_rule" "deny_internet_outbound" {
  name                        = "DenyInternetOutbound"
  priority                    = 4000
  direction                   = "Outbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = var.subnet_cidr
  destination_address_prefix  = "Internet"
  resource_group_name         = azurerm_resource_group.nsg_rg.name
  network_security_group_name = azurerm_network_security_group.app_nsg.name
  description                 = "Block unrestricted outbound Internet access from app subnet"
}

# ------------------------------------------------------------------------------
# ASSOCIATE NSG WITH THE SUBNET (Critical step!)
# ------------------------------------------------------------------------------
resource "azurerm_subnet_network_security_group_association" "app_nsg_assoc" {
  subnet_id                 = azurerm_subnet.app_subnet.id
  network_security_group_id = azurerm_network_security_group.app_nsg.id
}
