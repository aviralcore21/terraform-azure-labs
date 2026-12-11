# 📅 Day 11: Running `terraform plan`, Saving Plan Files & Security Best Practices

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AzureRM](https://img.shields.io/badge/AzureRM-v3.117.1-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![Day](https://img.shields.io/badge/Day-11_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 11**, we focus on **`terraform plan`**—Terraform's dry-run execution preview that shows **exactly what infrastructure changes Terraform will perform** before touching anything in Microsoft Azure.

In production DevOps workflows, engineers don't just view a plan in the terminal—they **save the execution plan** to a binary plan file (e.g., `dev.tfplan`) so that `terraform apply` executes the **exact reviewed changes** without unexpected drift. At the same time, saved plan files contain sensitive infrastructure data and **must never be committed to Git**.

---

## 🎯 Day 11 Objectives

- [x] Build a multi-resource Azure networking configuration (`RG`, `VNet`, `Subnet`, `NSG`).
- [x] Understand what happens internally during `terraform plan`.
- [x] Save an execution plan to disk using `-out=dev.tfplan` (and PowerShell quoting `"-out=dev.tfplan"`).
- [x] Learn how to inspect a saved binary plan file using `terraform show`.
- [x] Interpret plan action symbols (`+`, `~`, `-`, `-/+`, `<=`).
- [x] Understand why `.tfplan` files are sensitive and verify they are excluded by `.gitignore`.

---

## ⚙️ How `terraform plan` Works

```mermaid
flowchart TD
    A["1. Read Local Configuration\n(*.tf & *.tfvars)"] --> D["4. Compute Diff\n(Desired vs. Actual State)"]
    B["2. Read Recorded State\n(terraform.tfstate)"] --> D
    C["3. Refresh Live Infrastructure\n(Query Azure ARM APIs)"] --> D
    D --> E["Display Action Summary\n(+ Create, ~ Update, - Destroy)"]
    D --> F["Save Binary Plan File\n(-out=dev.tfplan)"]
```

### Key Phases of `terraform plan`:
1. **Reads State & Configuration**: Loads `.tf` configuration files and existing `terraform.tfstate` (if any).
2. **Refreshes Cloud State**: Queries Azure ARM APIs to detect real-world drift (unless `-refresh=false` is used).
3. **Calculates the Execution Plan**: Builds a dependency graph and compares desired vs. current state.
4. **Outputs or Saves the Plan**: Prints the diff to stdout, and optionally writes an immutable binary plan file via `-out=<filename>`.

---

## 🔍 Reading Plan Action Symbols

Every resource in a `terraform plan` output is prefixed with a symbol indicating the action Terraform proposes:

| Symbol | Meaning | What Happens on Apply |
| :---: | :--- | :--- |
| **`+`** | **Create** | A brand-new resource will be provisioned in Azure |
| **`-`** | **Destroy** | An existing resource (removed from `.tf`) will be deleted |
| **`~`** | **Update in-place** | Resource properties (e.g. `tags`, NSG rules) will be modified without recreating |
| **`-/+`** | **Destroy and Replace** | Changing an immutable field (e.g. `location` or `name`) forces deletion then recreation |
| **`<=`** | **Read (Data Source)** | A `data` block will read information from Azure |

---

## 🏗️ Proposed Changes in This Configuration (`main.tf`)

This Day 11 configuration defines **4 Azure resources** and **4 outputs**:

| Order | Resource Address | Resource Name | Purpose & Proposed Action |
| :---: | :--- | :--- | :--- |
| **1** | `azurerm_resource_group.plan_rg` | `rg-day11-plan-demo-dev` | **`+ create`** — Logical container in `East US` |
| **2** | `azurerm_virtual_network.plan_vnet` | `vnet-day11-dev` | **`+ create`** — Virtual Network (`10.11.0.0/16`) referencing `plan_rg` |
| **3** | `azurerm_subnet.plan_subnet` | `snet-day11-web` | **`+ create`** — Web subnet (`10.11.1.0/24`) inside `plan_vnet` |
| **4** | `azurerm_network_security_group.plan_nsg` | `nsg-day11-dev` | **`+ create`** — NSG with inbound `AllowHTTPS` (TCP `443`) rule |

### Proposed Outputs (`outputs.tf`):
- `resource_group_id` *(known after apply)*
- `vnet_id` *(known after apply)*
- `subnet_id` *(known after apply)*
- `nsg_id` *(known after apply)*

> [!NOTE]
> Attributes marked `(known after apply)` are computed by Azure only after the resource is actually created (such as Azure Resource Manager IDs).

---

## 💻 Step-by-Step Commands: Running & Saving a Plan

### 1. Ensure Azure Authentication is Active
`terraform plan` connects to Azure to verify credentials and refresh state. If your Azure CLI session has expired, re-authenticate first:
```powershell
az login
az account show --output table
```

### 2. Initialize & Validate
```powershell
terraform init
terraform validate
```

### 3. Generate & Save the Plan File
> [!TIP]
> **PowerShell Tip**: In Windows PowerShell, wrap `-out=dev.tfplan` in quotes (`"-out=dev.tfplan"`) so PowerShell does not split the `=` argument or throw `Too many command line arguments`.

```powershell
terraform plan "-out=dev.tfplan"
```

### 4. Inspect a Saved Plan File
Saved `.tfplan` files are binary—not plain text. Use `terraform show` to inspect them cleanly:

```powershell
# Human-readable view of the saved plan
terraform show dev.tfplan

# Machine-readable JSON format (useful for OPA / policy checks in CI)
terraform show -json dev.tfplan
```

### 5. Apply a Saved Plan (When Ready to Provision)
Passing the saved plan file to `apply` guarantees Terraform executes **only** what you reviewed—without prompting again:
```powershell
terraform apply "dev.tfplan"
```

---

## 🔐 Why You Must NEVER Commit `.tfplan` Files to Git

> [!CAUTION]
> **Plan files are sensitive artifacts!** Never commit `*.tfplan` files to GitHub or any shared repository.

### Security Risks of `.tfplan` Files:
1. **Plaintext Secrets & Variables**: A saved plan captures evaluated input variables, connection strings, passwords, SAS tokens, and resource metadata in plaintext inside the binary structure.
2. **Infrastructure Blueprint Exposure**: Exposes internal IPs, subnet CIDR blocks, subscription IDs, and security rules.
3. **Stale Execution Risk**: Applying an outdated plan file checked into Git can cause destructive state mismatches.

### How This Repo Protects Against Accidental Commits:
The root `.gitignore` explicitly blocks all plan files:
```gitignore
# Include tfplan files to prevent accidental commits of planned actions
*.tfplan*
```
Before committing changes, always verify with:
```powershell
git status
```
Confirm that `*.tfplan` and `.terraform/` never appear in untracked or staged files.

---

## 🛠️ Useful `terraform plan` Flags

| Flag | Purpose |
| :--- | :--- |
| `"-out=dev.tfplan"` | Saves the generated plan to a file for deterministic `apply` or inspection |
| `-destroy` | Generates a speculative plan showing what `terraform destroy` would delete |
| `-refresh=false` | Skips querying Azure APIs for faster offline diffing against local state |
| `-var="environment=prod"` | Overrides a variable inline for this plan run |
| `-detailed-exitcode` | Returns exit code `0` (no changes), `1` (error), or `2` (changes present) — ideal for CI |

---

## ⏭️ Next Step (Day 12)
Now that we know how to preview, save, and inspect execution plans safely:  
👉 **Day 12: Provisioning & Inspecting Live Infrastructure with `terraform apply` and `terraform destroy`!**
