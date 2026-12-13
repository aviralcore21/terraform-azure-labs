# 📅 Day 15: Creating an Azure Resource Group (`azurerm_resource_group`) — Inputs & Outputs

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AzureRM](https://img.shields.io/badge/AzureRM-v3.117.1-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group)
[![Day](https://img.shields.io/badge/Day-15_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 15**, we build a clean, production-aligned Terraform configuration to provision an **Azure Resource Group** (`azurerm_resource_group`), complete with **validated input variables**, **Cloud Adoption Framework (CAF) naming conventions** using `locals`, and **structured outputs**.

An **Azure Resource Group** is the foundational logical container in Microsoft Azure that holds related cloud resources (networks, VMs, storage accounts, databases) so they can share a lifecycle, RBAC permissions, and cost-tracking tags.

---

## 🎯 Day 15 Objectives

- [x] Provision an `azurerm_resource_group` using Terraform best practices.
- [x] Enforce naming conventions (`rg-<project>-<env>-<region>`) using `locals`.
- [x] Define strongly typed, validated **Input Variables** in `variables.tf`.
- [x] Expose useful resource attributes via **Outputs** in `outputs.tf`.
- [x] Document all **Requirements**, **Resources**, **Inputs**, and **Outputs** cleanly (industry `terraform-docs` style).

---

## 🔄 Inputs $\rightarrow$ Resource $\rightarrow$ Outputs Flow

```mermaid
flowchart LR
    subgraph Inputs["📥 variables.tf"]
        V1["project_name ('azlabs')"]
        V2["environment ('dev')"]
        V3["location ('East US')"]
        V4["managed_by ('Terraform')"]
        V5["extra_tags ({})"]
    end

    subgraph Logic["⚙️ locals & main.tf"]
        LOC["Naming Convention:\nrg-azlabs-dev-eastus"]
        RG["azurerm_resource_group.main"]
        LOC --> RG
    end

    subgraph Outputs["📤 outputs.tf"]
        O1["resource_group_id"]
        O2["resource_group_name"]
        O3["resource_group_location"]
        O4["resource_group_tags"]
    end

    Inputs --> Logic --> Outputs
```

---

## 📋 Requirements

| Name | Version |
| :--- | :--- |
| `terraform` | `>= 1.5.0` |
| `azurerm` | `~> 3.0` |

## 🔌 Providers

| Name | Version |
| :--- | :--- |
| `azurerm` | `~> 3.0` (`v3.117.1` locked) |

## 🧱 Resources

| Name | Type | Description |
| :--- | :--- | :--- |
| `azurerm_resource_group.main` | `resource` | Creates the Azure Resource Group with standardized CAF naming and merged tags |

---

## 📥 Inputs (`variables.tf`)

| Name | Description | Type | Default | Validation / Constraints | Required |
| :--- | :--- | :---: | :--- | :--- | :---: |
| `project_name` | Short lowercase project identifier used in resource naming | `string` | `"azlabs"` | Must match `^[a-z0-9-]+$` (lowercase letters, numbers, hyphens) | No |
| `environment` | Deployment environment | `string` | `"dev"` | Must be one of: `dev`, `staging`, `prod` | No |
| `location` | Azure region where the Resource Group will be created | `string` | `"East US"` | Must be one of: `East US`, `East US 2`, `West US`, `West Europe`, `Central India` | No |
| `managed_by` | Tool or team managing this infrastructure | `string` | `"Terraform"` | Any non-empty string | No |
| `extra_tags` | Optional custom tags merged with standard governance tags | `map(string)` | `{}` | Key-value string pairs | No |

### Computed Naming & Tagging (`locals` in `main.tf`)
- **Generated Resource Group Name**: `rg-${var.project_name}-${var.environment}-${replace(lower(var.location), " ", "")}`  
  *(With default values, evaluates to: **`rg-azlabs-dev-eastus`**)*
- **Applied Tags**: Combines default governance tags (`Day`, `Project`, `Environment`, `ManagedBy`) with any user-supplied `extra_tags`.

---

## 📤 Outputs (`outputs.tf`)

| Name | Description | Value Expression | Example Output |
| :--- | :--- | :--- | :--- |
| `resource_group_id` | The fully qualified Azure Resource Manager ID of the Resource Group | `azurerm_resource_group.main.id` | `/subscriptions/<sub-id>/resourceGroups/rg-azlabs-dev-eastus` |
| `resource_group_name` | The generated name of the Azure Resource Group | `azurerm_resource_group.main.name` | `"rg-azlabs-dev-eastus"` |
| `resource_group_location` | The Azure region where the Resource Group resides | `azurerm_resource_group.main.location` | `"eastus"` |
| `resource_group_tags` | The complete set of tags applied to the Resource Group | `azurerm_resource_group.main.tags` | `{ "Day" = "15", "Environment" = "dev", ... }` |

---

## 💻 How to Run This Configuration

### 1. Customize Inputs (Optional)
Copy the example variable file to create your local `terraform.tfvars` (automatically ignored by `.gitignore`):
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

### 2. Initialize, Format & Validate
```powershell
terraform init
terraform fmt -check
terraform validate
```

### 3. Authenticate & Deploy to Azure
```powershell
az login
terraform plan "-out=rg.tfplan"
terraform apply "rg.tfplan"
```

### 4. Inspect Outputs & Verify in Azure
```powershell
# View all Terraform outputs
terraform output

# Query a single raw output value
terraform output -raw resource_group_name

# Verify directly using Azure CLI
az group show --name "rg-azlabs-dev-eastus" --output table
```

### 5. Clean Up
Because an Azure Resource Group costs **\$0.00/month**, it is safe to test—and good practice to remove when finished:
```powershell
terraform destroy
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Configuration syntax and schema verified |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 16)
Now that we have a standardized Resource Group module pattern with clean inputs and outputs:  
👉 **Day 16: Provisioning an Azure Virtual Network (VNet) & Subnets inside the Resource Group!**
