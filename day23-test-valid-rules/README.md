# 📅 Day 23: Input Variable Validation Rules & Automated Testing (`terraform test`)

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Terraform Test](https://img.shields.io/badge/Tests-6_Passed_%7C_0_Failed-2EA44F?style=for-the-badge&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform/language/tests)
[![Day](https://img.shields.io/badge/Day-23_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 23**, we harden our Terraform configurations with **custom input variable `validation` blocks** and verify both **valid** and **invalid** inputs using Terraform's native testing framework (`terraform test` with `mock_provider`).

Without validation rules, invalid inputs (like uppercase letters in an Azure Storage Account name or an open `0.0.0.0/0` SSH CIDR) are only caught minutes later when Azure ARM rejects the API call during `terraform apply`. Custom `validation` blocks enforce **shift-left quality**: catching bad inputs instantly during `plan` with clear, actionable error messages.

---

## 🎯 Day 23 Objectives

- [x] Implement 6 real-world `validation` rules inside `variables.tf`.
- [x] Use built-in Terraform functions (`contains()`, `regex()`, `can()`, `cidrhost()`, `length()`, `floor()`).
- [x] Write an automated `.tftest.hcl` test suite (`tests/validation.tftest.hcl`) with `mock_provider "azurerm" {}`.
- [x] Verify **valid inputs pass** and **invalid inputs fail** as expected using `expect_failures`.
- [x] Observe CLI validation diagnostics directly via `terraform plan -var=...`.

---

## 🧱 Anatomy of a Variable Validation Block

```hcl
variable "storage_account_name" {
  type        = string
  description = "Globally unique Azure Storage Account name (3-24 lowercase letters and digits only)"
  default     = "stazlabsday23dev01"

  validation {
    condition     = length(var.storage_account_name) >= 3 && length(var.storage_account_name) <= 24 && can(regex("^[a-z0-9]+$", var.storage_account_name))
    error_message = "storage_account_name must be 3-24 characters using ONLY lowercase letters and numbers (no hyphens or uppercase)."
  }
}
```

- **`condition`**: Must evaluate to `true` (valid) or `false` (invalid). Wrap functions that throw errors (like `regex()` or `cidrhost()`) inside **`can(...)`** so invalid strings return `false` cleanly instead of crashing evaluation.
- **`error_message`**: Clear human-readable message explaining the exact constraint when validation fails.

---

## 📋 Implemented Validation Rules (`variables.tf`)

| Variable | Rule Pattern | What It Enforces | Example Valid | Example Invalid |
| :--- | :--- | :--- | :--- | :--- |
| **`environment`** | `contains(...)` | Must be `dev`, `staging`, or `prod` | `"prod"` | `"qa"` |
| **`project_name`** | `length()` + `can(regex(...))` | 3–12 chars; lowercase letters, digits, hyphens | `"finops-app"` | `"My_App"` |
| **`storage_account_name`** | `length()` + `can(regex(...))` | Azure Storage rule: 3–24 chars, lowercase alphanumeric only (no hyphens!) | `"stfinopsprod001"` | `"Invalid-Storage-Name"` |
| **`vnet_cidr`** | `can(cidrhost(...))` + `split()` | Valid IPv4 CIDR with prefix `/24` or larger ($\le 24$) | `"10.50.0.0/16"` | `"10.23.0.0/28"` |
| **`allowed_ssh_cidr`** | Security Guardrail + `cidrhost()` | Valid CIDR; blocks wildcard `*` and `0.0.0.0/0` | `"198.51.100.25/32"` | `"0.0.0.0/0"` |
| **`vm_instance_count`** | Numeric Range + `floor()` | Whole integer between `1` and `5` | `3` | `10` or `2.5` |

---

## 🧪 Automated Test Suite (`tests/validation.tftest.hcl`)

Using Terraform's native test framework (introduced in Terraform 1.6+, with `mock_provider` in 1.7+), we test both valid and invalid inputs deterministically without requiring live Azure credentials:

```hcl
mock_provider "azurerm" {}

# Valid case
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

# Invalid case example
run "invalid_storage_name_rejected" {
  command = plan
  variables {
    storage_account_name = "Invalid-Storage-Name"
  }
  expect_failures = [
    var.storage_account_name,
  ]
}
```

### Actual `terraform test` Execution Output:

```powershell
terraform test
```
```plaintext
tests\validation.tftest.hcl... in progress
  run "valid_inputs_pass"... pass
  run "invalid_environment_rejected"... pass
  run "invalid_storage_name_rejected"... pass
  run "invalid_vnet_cidr_too_small_rejected"... pass
  run "invalid_open_ssh_cidr_rejected"... pass
  run "invalid_instance_count_rejected"... pass
tests\validation.tftest.hcl... tearing down
tests\validation.tftest.hcl... pass

Success! 6 passed, 0 failed.
```

---

## 🔍 Testing Invalid Inputs via `terraform plan` CLI

Running `terraform plan` with invalid `-var` overrides produces clear, pinpointed error messages:

```powershell
terraform plan -var="environment=qa" -var="storage_account_name=Invalid-Name"
```

**Actual Validation Diagnostics:**
```plaintext
╷
│ Error: Invalid value for variable
│ 
│   on variables.tf line 6:
│    6: variable "environment" {
│     ├────────────────
│     │ var.environment is "qa"
│ 
│ Invalid environment: must be one of 'dev', 'staging', or 'prod'.
│ 
│ This was checked by the validation rule at variables.tf:11,3-13.
╵
╷
│ Error: Invalid value for variable
│ 
│   on variables.tf line 30:
│   30: variable "storage_account_name" {
│     ├────────────────
│     │ var.storage_account_name is "Invalid-Name"
│ 
│ storage_account_name must be 3-24 characters using ONLY lowercase letters
│ and numbers (no hyphens or uppercase).
│ 
│ This was checked by the validation rule at variables.tf:35,3-13.
╵
```

---

## 🛠️ Essential Validation Functions Cheat Sheet

| Function | Purpose | Example |
| :--- | :--- | :--- |
| `can(expr)` | Returns `true` if `expr` evaluates without errors, `false` otherwise | `can(cidrhost(var.cidr, 0))` |
| `contains(list, val)` | Checks if a value exists in an allowed list | `contains(["dev", "prod"], var.env)` |
| `regex(pattern, str)` | Matches string against regular expression (combine with `can()`) | `can(regex("^[a-z0-9]+$", var.name))` |
| `length(val)` | Returns character count of string or element count of list/map | `length(var.name) <= 24` |
| `alltrue(list)` | Returns `true` if every boolean element in a list is `true` | `alltrue([for c in var.cidrs : can(cidrhost(c, 0))])` |

---

## 📊 Verification Status

| Check | Status | Result |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check -recursive`** | ✅ **Passed** | Canonical HCL formatting verified across root and `tests/` |
| **`terraform validate`** | ✅ **Passed** | `Success! The configuration is valid.` |
| **`terraform test`** | ✅ **Passed** | **`Success! 6 passed, 0 failed.`** |

---

## ⏭️ Next Step (Day 24)
Now that our inputs are protected by automated validation rules and tests:  
👉 **Day 24: Configuring an Azure Storage Account Remote Backend (`azurerm`) for Shared State!**
