# ==============================================================================
# NATIVE TERRAFORM TESTS: Valid & Invalid Input Variable Validation
# ==============================================================================
# Run with: terraform test
# Uses mock_provider "azurerm" so validation tests run locally & deterministically
# without requiring live Azure API calls or credentials.
# ==============================================================================

mock_provider "azurerm" {}

# 1. Valid Inputs Test (Should Pass)
run "valid_inputs_pass" {
  command = plan

  variables {
    environment          = "prod"
    project_name         = "finops-app"
    storage_account_name = "stfinopsprod001"
    vnet_cidr            = "10.50.0.0/16"
    allowed_ssh_cidr     = "198.51.100.25/32"
    vm_instance_count    = 3
  }

  assert {
    condition     = azurerm_resource_group.val_rg.name == "rg-finops-app-prod-day23"
    error_message = "Resource group name did not match expected validated pattern."
  }
}

# 2. Invalid Environment Test (Should Fail Validation)
run "invalid_environment_rejected" {
  command = plan

  variables {
    environment = "qa"
  }

  expect_failures = [
    var.environment,
  ]
}

# 3. Invalid Storage Account Name (Hyphens & Uppercase Rejected)
run "invalid_storage_name_rejected" {
  command = plan

  variables {
    storage_account_name = "Invalid-Storage-Name"
  }

  expect_failures = [
    var.storage_account_name,
  ]
}

# 4. Invalid VNet CIDR (Prefix /28 Too Small)
run "invalid_vnet_cidr_too_small_rejected" {
  command = plan

  variables {
    vnet_cidr = "10.23.0.0/28"
  }

  expect_failures = [
    var.vnet_cidr,
  ]
}

# 5. Invalid SSH CIDR (Open Internet 0.0.0.0/0 Rejected)
run "invalid_open_ssh_cidr_rejected" {
  command = plan

  variables {
    allowed_ssh_cidr = "0.0.0.0/0"
  }

  expect_failures = [
    var.allowed_ssh_cidr,
  ]
}

# 6. Invalid Instance Count (Out of Range & Non-Integer Rejected)
run "invalid_instance_count_rejected" {
  command = plan

  variables {
    vm_instance_count = 10
  }

  expect_failures = [
    var.vm_instance_count,
  ]
}
