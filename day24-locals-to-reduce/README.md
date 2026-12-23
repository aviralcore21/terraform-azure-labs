# 📅 Day 24: Using Terraform `locals` to Reduce Repetition (DRY Infrastructure)

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Terraform Test](https://img.shields.io/badge/Tests-2_Passed_%7C_0_Failed-2EA44F?style=for-the-badge&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform/language/values/locals)
[![Day](https://img.shields.io/badge/Day-24_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 24**, we apply the **DRY (Don't Repeat Yourself)** principle using **Terraform Local Values (`locals`)**.

In growing Azure configurations, engineers often repeat the exact same naming expressions, tag maps, string transformations, and environment conditions across dozens of resources. By extracting computed logic into a dedicated `locals.tf` block and referencing `local.<name>`, your `main.tf` becomes cleaner, easier to maintain, and far less prone to copy-paste typos.

---

## 🎯 Day 24 Objectives

- [x] Separate external inputs (`variables.tf`) from internal derived values (`locals.tf`).
- [x] Eliminate repeated naming prefixes, tag blocks, and environment conditionals using `locals`.
- [x] Derive sanitized Azure Storage Account names (`replace()`, `lower()`, `substr()`) cleanly.
- [x] Build an environment lookup map (`dev` $\rightarrow$ `LRS`, `prod` $\rightarrow$ `GRS`) inside `locals`.
- [x] Understand **when `locals` are useful** vs. when to use `variable`.
- [x] Verify computed local values across `dev` and `prod` using `terraform test`.

---

## 🔄 Before vs. After Using `locals`

### ❌ Without `locals` (Repetitive & Fragile)
```hcl
resource "azurerm_resource_group" "rg" {
  name     = "rg-${lower(var.project_name)}-${var.environment}-${replace(lower(var.location), " ", "")}"
  location = var.location
  tags     = merge({ Project = var.project_name, Environment = var.environment, ManagedBy = "Terraform" }, var.extra_tags)
}

resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${lower(var.project_name)}-${var.environment}-${replace(lower(var.location), " ", "")}"
  ...
  tags                = merge({ Project = var.project_name, Environment = var.environment, ManagedBy = "Terraform" }, var.extra_tags)
}
```

### ✅ With `locals` (`locals.tf` + Clean `main.tf`)
```hcl
# locals.tf
locals {
  region_slug = replace(lower(var.location), " ", "")
  name_prefix = lower("${var.project_name}-${var.environment}-${local.region_slug}")
  common_tags = merge({ Day = "24", Project = var.project_name, Environment = var.environment }, var.extra_tags)
}

# main.tf
resource "azurerm_resource_group" "rg" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "vnet" {
  name     = "vnet-${local.name_prefix}"
  ...
  tags     = local.common_tags
}
```

---

## 🧠 When Are `locals` Useful? (5 Key Use Cases)

```mermaid
flowchart TD
    L["When to Use locals {}"] --> U1["1. Standardized Naming Prefixes\n(CAF conventions & sanitization)"]
    L --> U2["2. Centralized Resource Tags\n(merge() base + custom tags)"]
    L --> U3["3. Environment Lookup Maps\n(dev vs. staging vs. prod SKUs)"]
    L --> U4["4. Complex Expressions & CIDR Math\n(cidrsubnet(), regex(), substr())"]
    L --> U5["5. Hiding Internal Constants\n(Not exposed as caller inputs)"]
```

1. **Enforcing Naming Conventions**: Compute `name_prefix` once (`az-labs-dev-eastus`), or transform strings for strict Azure naming rules (e.g., Storage Accounts disallow hyphens and max out at 24 characters: `stazlabsdeveastus01`).
2. **Centralizing Tag Governance**: Merge mandatory FinOps/governance tags (`Project`, `Environment`, `CostCenter`, `ManagedBy`) with `var.extra_tags` once and apply `tags = local.common_tags` everywhere.
3. **Environment-Based Configuration Lookups**: Replace messy nested ternary expressions (`var.env == "prod" ? "GRS" : "LRS"`) with a clean lookup map (`local.env_settings[var.environment]`).
4. **Complex Expressions & Derived Collections**: Pre-compute `cidrsubnet()` maps or `flatten()` lists in `locals.tf` so `for_each` loops in `main.tf` stay readable.
5. **Keeping Module Interfaces Clean**: Keep internal constants or derived helpers out of `variables.tf` so callers cannot accidentally override derived values.

---

## ⚖️ Input `variable` vs. `local` Comparison

| Aspect | Input Variables (`variable "..."`) | Local Values (`locals { ... }`) |
| :--- | :--- | :--- |
| **Analogy** | **Function Parameters** (caller inputs) | **Private Local Variables** (internal helpers) |
| **Can Caller Override?** | **Yes** (via `-var`, `.tfvars`, `TF_VAR_*`) | **No** (computed internally only) |
| **Can Reference Other Vars?** | **No** (defaults must be static literals) | **Yes** (can combine `var.*`, `data.*`, and other `local.*`) |
| **Supports Functions?** | **No** (cannot run `lower()`/`merge()` in `default`) | **Yes** (full HCL expressions & built-in functions) |
| **Reference Syntax** | `var.<name>` | `local.<name>` *(singular!)* |

> [!TIP]
> **Common Beginner Gotcha**: The block keyword is plural (**`locals { ... }`**), while references to it are singular (**`local.name_prefix`**)!

---

## ⚠️ When NOT to Use `locals`

- **Don't over-abstract one-off values**: Wrapping a literal used only once in `locals` adds extra indirection without reducing repetition.
- **Don't hide required user inputs**: If an operator should be able to change a value per deployment (like `location` or `environment`), make it a `variable`, not a `local`.

---

## 🧪 Automated Verification (`terraform test`)

Using `tests/locals.tftest.hcl` with `mock_provider "azurerm" {}`, we verified that `locals.tf` evaluates `dev` and `prod` configurations accurately:

```powershell
terraform fmt -check -recursive
terraform validate
terraform test
```

**Actual Test Output:**
```plaintext
Success! The configuration is valid.

tests\locals.tftest.hcl... in progress
  run "dev_locals_evaluation"... pass
  run "prod_locals_lookup"... pass
tests\locals.tftest.hcl... tearing down
tests\locals.tftest.hcl... pass

Success! 2 passed, 0 failed.
```

---

## 📋 Commands Reference (Day 24)

| Command | Purpose |
| :--- | :--- |
| `terraform fmt -check -recursive` | Verifies formatting across `.tf` files and `tests/` |
| `terraform validate` | Validates HCL expressions and references to `local.*` |
| `terraform test` | Executes unit tests validating computed `local.*` values |
| `terraform console` | Interactively inspect any `local.<name>` expression |

---

## ⏭️ Next Step (Day 25)
Now that our configurations are modular, validated, and DRY with `locals`:  
👉 **Day 25: Using Data Sources (`data` blocks) to Query Existing Azure Resources!**
