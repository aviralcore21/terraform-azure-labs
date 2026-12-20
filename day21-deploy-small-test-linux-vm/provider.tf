provider "azurerm" {
  features {
    virtual_machine {
      # Automatically deletes the OS Managed Disk when the VM is destroyed
      delete_os_disk_on_deletion = true
    }
  }
}
