# ==============================================================================
# Day 21: Small Test Ubuntu Linux Virtual Machine Stack
# ==============================================================================

# Optional ephemeral SSH key pair when var.ssh_public_key is not provided
resource "tls_private_key" "ssh" {
  count = var.ssh_public_key == "" ? 1 : 0

  algorithm = "ED25519"
}

locals {
  effective_ssh_public_key = var.ssh_public_key != "" ? var.ssh_public_key : tls_private_key.ssh[0].public_key_openssh
}

# 1. Resource Group
resource "azurerm_resource_group" "vm_rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# 2. Virtual Network & Subnet
resource "azurerm_virtual_network" "vm_vnet" {
  name                = "vnet-day21-vm"
  location            = azurerm_resource_group.vm_rg.location
  resource_group_name = azurerm_resource_group.vm_rg.name
  address_space       = ["10.21.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "vm_subnet" {
  name                 = "snet-day21-vm"
  resource_group_name  = azurerm_resource_group.vm_rg.name
  virtual_network_name = azurerm_virtual_network.vm_vnet.name
  address_prefixes     = ["10.21.1.0/24"]
}

# 3. Network Security Group (Least-Privilege SSH from Trusted Admin IP Only)
resource "azurerm_network_security_group" "vm_nsg" {
  name                = "nsg-day21-vm"
  location            = azurerm_resource_group.vm_rg.location
  resource_group_name = azurerm_resource_group.vm_rg.name
  tags                = var.tags
}

resource "azurerm_network_security_rule" "allow_ssh" {
  name                        = "AllowSSHFromTrustedAdmin"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = var.allowed_admin_cidr
  destination_address_prefix  = "10.21.1.0/24"
  resource_group_name         = azurerm_resource_group.vm_rg.name
  network_security_group_name = azurerm_network_security_group.vm_nsg.name
}

resource "azurerm_subnet_network_security_group_association" "vm_subnet_nsg" {
  subnet_id                 = azurerm_subnet.vm_subnet.id
  network_security_group_id = azurerm_network_security_group.vm_nsg.id
}

# 4. Public IP & Network Interface
resource "azurerm_public_ip" "vm_pip" {
  name                = "pip-day21-vm"
  location            = azurerm_resource_group.vm_rg.location
  resource_group_name = azurerm_resource_group.vm_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-day21-vm"
  location            = azurerm_resource_group.vm_rg.location
  resource_group_name = azurerm_resource_group.vm_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.vm_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pip.id
  }

  tags = var.tags
}

# 5. Small Test Linux Virtual Machine (Ubuntu 22.04 LTS on Standard_B1s)
resource "azurerm_linux_virtual_machine" "test_vm" {
  name                            = var.vm_name
  resource_group_name             = azurerm_resource_group.vm_rg.name
  location                        = azurerm_resource_group.vm_rg.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.vm_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = local.effective_ssh_public_key
  }

  os_disk {
    name                 = "osdisk-${var.vm_name}"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = var.tags
}
