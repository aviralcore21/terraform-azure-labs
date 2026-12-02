# ==============================================================================
# Minimal Resource Configuration for Initialization Lab
# ==============================================================================

resource "azurerm_resource_group" "init_demo" {
  name     = "rg-day08-init-demo"
  location = "East US"

  tags = {
    Day         = "08"
    Topic       = "Terraform Init"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
