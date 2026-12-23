# ==============================================================================
# NATIVE TERRAFORM TESTS FOR LOCAL VALUES
# ==============================================================================

mock_provider "azurerm" {}

run "dev_locals_evaluation" {
  command = plan

  variables {
    project_name = "az-labs"
    environment  = "dev"
    location     = "East US"
    extra_tags   = { Owner = "DevOps-Learner" }
  }

  assert {
    condition     = azurerm_resource_group.rg.name == "rg-az-labs-dev-eastus"
    error_message = "Expected standardized RG name rg-az-labs-dev-eastus."
  }

  assert {
    condition     = azurerm_storage_account.sa.name == "stazlabsdeveastus01"
    error_message = "Expected hyphen-free storage account name stazlabsdeveastus01."
  }

  assert {
    condition     = azurerm_storage_account.sa.account_replication_type == "LRS"
    error_message = "Expected LRS replication for dev environment."
  }

  assert {
    condition     = azurerm_resource_group.rg.tags["Owner"] == "DevOps-Learner" && azurerm_resource_group.rg.tags["CostCenter"] == "Engineering-Sandbox"
    error_message = "Expected merged extra_tags and dev CostCenter tag."
  }
}

run "prod_locals_lookup" {
  command = plan

  variables {
    project_name = "az-labs"
    environment  = "prod"
    location     = "West Europe"
  }

  assert {
    condition     = azurerm_storage_account.sa.account_replication_type == "GRS"
    error_message = "Expected GRS replication for prod environment."
  }

  assert {
    condition     = azurerm_resource_group.rg.tags["CostCenter"] == "Production-Ops"
    error_message = "Expected Production-Ops CostCenter tag for prod."
  }
}
