# 📅 Day 10: Running `terraform fmt` & Enforcing Code Consistency

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Style](https://img.shields.io/badge/Style-Canonical_HCL-0089D6?style=for-the-badge&logo=hashicorp&logoColor=white)](https://developer.hashicorp.com/terraform/cli/commands/fmt)
[![Day](https://img.shields.io/badge/Day-10_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 10**, we focus on **`terraform fmt`**—Terraform's built-in code formatter that automatically rewrites HashiCorp Configuration Language (HCL) files into a **single canonical format and style**.

In real-world DevOps teams, multiple engineers collaborate on the same Terraform repository across different editors and operating systems. Without automated formatting, Pull Requests quickly fill up with indentation mismatches, misaligned equals signs, and whitespace noise. Running `terraform fmt` solves this instantly by enforcing one consistent, HashiCorp-standard style across the entire codebase.

---

## 🎯 Day 10 Objectives

- [x] Understand what `terraform fmt` does and which rules it enforces.
- [x] Test unformatted `.tf` files using `terraform fmt -check`.
- [x] Run `terraform fmt` to automatically format all configuration files.
- [x] Compare **Before vs. After** formatting transformations.
- [x] Understand how consistent formatting improves team velocity, Git diffs, and CI/CD pipelines.

---

## 💡 How `terraform fmt` Improves Consistency

```mermaid
flowchart LR
    A["Developer A\n(4-space tabs, unaligned '=')"] --> C["terraform fmt"]
    B["Developer B\n(No indentation, mixed spacing)"] --> C
    C --> D["Canonical HCL Standard\n(2-space indent, aligned '=')"]
    D --> E["Clean Git Diffs &\nFaster PR Reviews"]
```

### 1. Eliminates Style Debates ("Bikeshedding")
Instead of engineers debating whether to use 2 spaces vs. 4 spaces or how to align arguments, `terraform fmt` establishes an opinionated, zero-configuration standard—similar to `gofmt` in Go or `prettier` in JavaScript.

### 2. Produces Clean, Meaningful Git Diffs
When every file follows identical formatting rules:
- Adding a single tag or changing a CIDR block only highlights the **actual logic change** in `git diff`.
- Reviewers don't waste time scanning past dozens of re-indented lines in Pull Requests.

### 3. Improves Readability & Reduces Human Error
`terraform fmt` enforces:
- **Consistent 2-space indentation** for nested blocks and maps.
- **Vertical alignment of `=` signs** for consecutive single-line arguments inside the same block, making key-value pairs easy to scan at a glance.
- **Standard spacing** around operators, braces (`{}`), and comments (`#`).

### 4. Enables Automated CI/CD Quality Gates
In GitHub Actions or Azure DevOps pipelines, running `terraform fmt -check -recursive` catches unformatted code before it is ever merged to `main`.

---

## 🧪 Hands-On Lab Walkthrough: Before vs. After

### Step 1: Unformatted Configuration (Before `terraform fmt`)

We intentionally created unformatted `.tf` files in `day10-improves-consistency/` with zero indentation and unaligned `=` operators:

```hcl
# ❌ BEFORE: Hard to scan, missing indentation, unaligned '='
resource "azurerm_virtual_network" "fmt_vnet" {
name = "vnet-day10-${var.environment}"
address_space = ["10.100.0.0/16"]
location = azurerm_resource_group.fmt_rg.location
resource_group_name = azurerm_resource_group.fmt_rg.name

tags = {
Day = "10"
Consistency = "Enforced"
}
}
```

Checking formatting status before making changes:

```powershell
terraform fmt -check
```

**Actual Output:**
```plaintext
main.tf
outputs.tf
provider.tf
terraform.tf
variables.tf
```
> [!NOTE]
> `terraform fmt -check` returned **exit code `3`**, listing all 5 files that did not conform to canonical HCL formatting. (Exit code `3` is specifically designed so CI pipelines fail automatically when formatting is needed.)

---

### Step 2: Run `terraform fmt`

Execute the formatter in the working directory:

```powershell
terraform fmt
```

**Actual Output:**
```plaintext
main.tf
outputs.tf
provider.tf
terraform.tf
variables.tf
```
Terraform prints the filename of each file it modified in place.

---

### Step 3: Formatted Configuration (After `terraform fmt`)

Inspecting `main.tf` after running `terraform fmt`:

```hcl
# ✅ AFTER: Clean 2-space indentation and vertically aligned '=' signs
resource "azurerm_virtual_network" "fmt_vnet" {
  name                = "vnet-day10-${var.environment}"
  address_space       = ["10.100.0.0/16"]
  location            = azurerm_resource_group.fmt_rg.location
  resource_group_name = azurerm_resource_group.fmt_rg.name

  tags = {
    Day         = "10"
    Consistency = "Enforced"
  }
}
```

Verify that all files now pass the check:

```powershell
terraform fmt -check
```
**Actual Output:** *(No files listed — Exit Code `0`)*

---

## 🛠️ Essential `terraform fmt` Flags & Options

| Command | Behavior | Best Used For |
| :--- | :--- | :--- |
| `terraform fmt` | Formats all `.tf` and `.tfvars` files in the current directory | Daily local development before committing |
| `terraform fmt -recursive` | Formats files in the current directory **and all subdirectories** | Formatting an entire multi-folder repository at once |
| `terraform fmt -check` | Checks formatting without modifying files; exits non-zero (`3`) if unformatted | CI/CD pipelines & pre-commit checks |
| `terraform fmt -diff` | Prints a unified diff of formatting changes (requires `diff` in `PATH`) | Reviewing exact formatting edits before applying |
| `terraform fmt -write=false` | Prevents overwriting files on disk | Dry-run previews |
| `terraform fmt -list=false` | Suppresses printing the list of modified filenames | Quiet automated scripts |

---

## 🤖 Automating Consistency in DevOps Workflows

### 1. VS Code "Format on Save"
With the **HashiCorp Terraform** (`hashicorp.terraform`) extension installed, enable automatic formatting every time you press <kbd>Ctrl</kbd> + <kbd>S</kbd> in `.vscode/settings.json`:

```json
{
  "[terraform]": {
    "editor.defaultFormatter": "hashicorp.terraform",
    "editor.formatOnSave": true
  },
  "[terraform-vars]": {
    "editor.defaultFormatter": "hashicorp.terraform",
    "editor.formatOnSave": true
  }
}
```

### 2. GitHub Actions CI Check
Teams enforce consistency across every Pull Request using a workflow step like:

```yaml
- name: Check Terraform Formatting
  run: terraform fmt -check -recursive
```
If any contributor forgets to format their code, the PR check fails immediately with the exact list of unformatted files.

---

## 📋 Commands Reference (Day 10)

| Command | Purpose |
| :--- | :--- |
| `terraform fmt` | Format `.tf` files in the current directory |
| `terraform fmt -recursive` | Format `.tf` files across the entire repository tree |
| `terraform fmt -check` | Verify formatting compliance (exit code `0` = clean, `3` = needs formatting) |

---

## ⏭️ Next Step (Day 11)
Now that our HCL code is initialized, validated, and consistently formatted:  
👉 **Day 11: Previewing Infrastructure Changes with `terraform plan`!**
