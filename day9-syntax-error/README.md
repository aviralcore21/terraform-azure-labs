# 📅 Day 09: Running `terraform validate` & Troubleshooting Syntax Errors

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AzureRM](https://img.shields.io/badge/AzureRM-v3.117.1-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![Day](https://img.shields.io/badge/Day-09_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 09**, we explore **`terraform validate`**—Terraform's built-in static verification command that checks configuration files for syntax errors, type mismatches, missing required arguments, and broken references **before** making any network or API calls to Microsoft Azure.

To understand how `terraform validate` catches mistakes early, this lab walks through:
1. Running a **baseline validation** on a valid configuration.
2. Intentionally introducing a **syntax error** (`missing =` operator) and analyzing the exact HCL parser diagnostic.
3. **Fixing the error** and re-validating the configuration.

---

## 🎯 Day 09 Objectives

- [x] Understand what `terraform validate` checks (and what it does not check).
- [x] Run `terraform validate` on a clean, initialized Terraform configuration.
- [x] Introduce an intentional HCL syntax error in `main.tf`.
- [x] Interpret the exact file name, line number, and diagnostic message returned by Terraform.
- [x] Resolve the syntax error and verify with `terraform fmt -check` and `terraform validate`.

---

## 🔍 What Does `terraform validate` Check?

`terraform validate` runs locally against your `.tf` files and the cached provider schemas inside `.terraform/` (so `terraform init` must be run first).

```mermaid
flowchart LR
    A["*.tf Files"] --> B["1. HCL Syntax Parser\n(Braces, quotes, '=' signs)"]
    B --> C["2. Provider Schema Check\n(Valid resource types & arguments)"]
    C --> D["3. Type & Reference Check\n(var.*, local.*, resource references)"]
    D --> E{"Valid?"}
    E -- "Yes" --> F["✅ Success! The configuration is valid."]
    E -- "No" --> G["❌ Error with file, line & explanation"]
```

| Checked by `terraform validate` | NOT Checked by `terraform validate` |
| :--- | :--- |
| ✅ HCL syntax (missing `=`, unclosed `}` or `"`) | ❌ Azure authentication (`az login` / credentials) |
| ✅ Undeclared or misspelled `var.` / resource references | ❌ Remote state (`terraform.tfstate`) drift |
| ✅ Required arguments missing on a resource | ❌ Whether an Azure resource name is already taken globally |
| ✅ Invalid argument names or wrong data types | ❌ Azure RBAC permissions or subscription quotas |

> [!NOTE]
> `terraform validate` does **not** access remote state or Azure APIs, making it fast and safe to run inside local pre-commit hooks and CI/CD pipelines (`terraform init -backend=false && terraform validate`).

---

## 🧪 Step-by-Step Lab Walkthrough

### Step 1: Baseline Validation (Clean Configuration)

Our configuration in `day9-syntax-error/` contains:
- `terraform.tf` — Terraform and `azurerm` provider version constraints.
- `provider.tf` — `provider "azurerm" { features {} }`.
- `variables.tf` — `resource_group_name` and `location` variables.
- `main.tf` — `azurerm_resource_group.validate_rg` and `azurerm_virtual_network.validate_vnet`.
- `outputs.tf` — Outputs for `resource_group_id` and `vnet_id`.

Initialize the working directory and run `terraform validate`:

```powershell
terraform init
terraform validate
```

**Actual Output:**
```plaintext
Success! The configuration is valid.
```

---

### Step 2: Introduce an Intentional Syntax Error

To observe how Terraform catches syntax mistakes, we intentionally remove the assignment operator (`=`) from line 7 of `main.tf`:

```hcl
# ❌ BROKEN (Intentional syntax error on line 7: missing '=')
resource "azurerm_resource_group" "validate_rg" {
  name     = var.resource_group_name
  location var.location

  tags = {
    Day         = "09"
    Topic       = "Terraform Validate"
    Environment = "Learning"
    ManagedBy   = "Terraform"
  }
}
```

Now run `terraform validate`:

```powershell
terraform validate
```

**Actual Error Output:**
```plaintext
╷
│ Error: Invalid block definition
│ 
│   on main.tf line 7, in resource "azurerm_resource_group" "validate_rg":
│    7:   location var.location
│ 
│ Either a quoted string block label or an opening brace ("{") is expected
│ here.
╵
```

### 🔎 Understanding the Error Message
- **File & Line Number**: `on main.tf line 7, in resource "azurerm_resource_group" "validate_rg"` points directly to the broken line.
- **Why did Terraform say `Invalid block definition`?**  
  In HCL (HashiCorp Configuration Language), lines inside a block follow one of two structures:
  1. **Argument assignment**: `argument_name = value` (requires `=`)
  2. **Nested block**: `block_type "label" { ... }` (expects a quoted label or `{`)
  
  Because `=` was missing after `location`, the HCL parser assumed `location` was the start of a nested block rather than an argument!

---

### Step 3: Fix the Syntax Error & Re-Validate

Restore the missing `=` operator on line 7 of `main.tf`:

```hcl
# ✅ FIXED
resource "azurerm_resource_group" "validate_rg" {
  name     = var.resource_group_name
  location = var.location
```

Re-run formatting check and validation:

```powershell
terraform fmt -check
terraform validate
```

**Actual Output:**
```plaintext
Success! The configuration is valid.
```

---

## 🚨 Common HCL Syntax & Validation Errors Cheat Sheet

| Error Message | Common Cause | How to Fix |
| :--- | :--- | :--- |
| `Invalid block definition` | Missing `=` in an argument assignment (e.g. `location var.location`) | Add `=` between the argument name and its value |
| `Unclosed configuration block` | Missing closing curly brace `}` | Match every `{` with a corresponding `}` |
| `Unterminated template string` | Missing closing double quote `"` | Add the missing closing `"` on the string |
| `Reference to undeclared input variable` | Used `var.foo` without defining `variable "foo"` in `variables.tf` | Declare the variable or fix the typo in the variable name |
| `Missing required argument` | Omitted a mandatory argument (e.g., `location` on an RG) | Check AzureRM docs and supply the required argument |
| `Unsupported argument` | Misspelled an argument name (e.g., `locaton` instead of `location`) | Correct the argument spelling per the provider schema |

---

## 🛠️ Useful Validation & Quality Commands

| Command | Purpose |
| :--- | :--- |
| `terraform fmt` | Automatically formats `.tf` files to canonical HCL style |
| `terraform fmt -check` | Checks if files are properly formatted (returns non-zero exit code in CI if not) |
| `terraform validate` | Validates syntax, arguments, types, and internal references |
| `terraform validate -json` | Outputs validation results in machine-readable JSON for CI/CD pipelines |

---

## ⏭️ Next Step (Day 10)
Now that we can initialize providers and validate configurations with confidence:  
👉 **Day 10: Previewing Infrastructure Changes with `terraform plan`!**
