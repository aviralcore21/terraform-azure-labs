# ==============================================================================
# Day 20: Network Interface (NIC) with Subnet & NSG Associations
# ==============================================================================

# 1. Resource Group
resource "azurerm_resource_group" "nic_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# 2. Virtual Network & Subnet
resource "azurerm_virtual_network" "nic_vnet" {
  name                = "vnet-day20-nic"
  location            = azurerm_resource_group.nic_rg.location
  resource_group_name = azurerm_resource_group.nic_rg.name
  address_space       = [var.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "nic_subnet" {
  name                 = "snet-day20-workload"
  resource_group_name  = azurerm_resource_group.nic_rg.name
  virtual_network_name = azurerm_virtual_network.nic_vnet.name
  address_prefixes     = [var.subnet_cidr]
}

# 3. Network Security Group & Safe Rules
resource "azurerm_network_security_group" "nic_nsg" {
  name                = "nsg-day20-workload"
  location            = azurerm_resource_group.nic_rg.location
  resource_group_name = azurerm_resource_group.nic_rg.name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "allow_https" {
  name                        = "AllowHTTPSInbound"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "Internet"
  destination_address_prefix  = var.subnet_cidr
  resource_group_name         = azurerm_resource_group.nic_rg.name
  network_security_group_name = azurerm_network_security_group.nic_nsg.name
}

resource "azurerm_network_security_rule" "allow_admin_ssh" {
  name                        = "AllowSSHFromTrustedAdmin"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.allowed_admin_cidr
  destination_address_prefix  = var.subnet_cidr
  resource_group_name         = azurerm_resource_group.nic_rg.name
  network_security_group_name = azurerm_network_security_group.nic_nsg.name
}

# 4. Optional Public IP (Disabled by default to keep lab cost $0.00)
resource "azurerm_public_ip" "nic_pip" {
  count = var.attach_public_ip ? 1 : 0

  name                = "pip-day20-nic"
  location            = azurerm_resource_group.nic_rg.location
  resource_group_name = azurerm_resource_group.nic_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# 5. Network Interface Card (NIC) bound to the Subnet (and optional Public IP)
resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-day20-vm01"
  location            = azurerm_resource_group.nic_rg.location
  resource_group_name = azurerm_resource_group.nic_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.nic_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.attach_public_ip ? azurerm_public_ip.nic_pip[0].id : null
  }

  tags = var.tags
}

# 6A. Subnet-Level NSG Association (Recommended Default Best Practice)
resource "azurerm_subnet_network_security_group_association" "subnet_nsg" {
  subnet_id                 = azurerm_subnet.nic_subnet.id
  network_security_group_id = azurerm_network_security_group.nic_nsg.id
}

# 6B. Optional NIC-Level NSG Association (Use only when per-NIC micro-segmentation is needed)
resource "azurerm_network_interface_security_group_association" "nic_nsg" {
  count = var.associate_nsg_to_nic ? 1 : 0

  network_interface_id      = azurerm_network_interface.vm_nic.id
  network_security_group_id = azurerm_network_security_group.nic_nsg.id
}
