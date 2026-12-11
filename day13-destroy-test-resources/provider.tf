provider "azurerm" {
  features {
    resource_group {
      # Safety guardrail: prevents destroying a Resource Group if unmanaged resources exist inside it
      prevent_deletion_if_contains_resources = true
    }
  }
}
