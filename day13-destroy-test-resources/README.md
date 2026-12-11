# 📅 Day 13: Safe Infrastructure Teardown & Cleanup Verification (`terraform destroy`)

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Azure-Safe_Teardown-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://developer.hashicorp.com/terraform/cli/commands/destroy)
[![Day](https://img.shields.io/badge/Day-13_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 13**, we focus on **safe infrastructure teardown and cleanup verification**.

Provisioning resources in the cloud is only half the DevOps lifecycle—tearing them down **safely, predictably, and completely** is just as critical to prevent cloud cost leaks, orphaned disks/IPs, and accidental deletion of production data.

---

## 🎯 Day 13 Objectives

- [x] Understand how Terraform calculates **reverse dependency order** during `terraform destroy`.
- [x] Practice safe pre-destroy checks (`terraform state list` and `terraform plan -destroy`).
- [x] Configure protective guardrails (`prevent_deletion_if_contains_resources` and `lifecycle { prevent_destroy }`).
- [x] Verify local state cleanliness across the repository (zero orphaned `.tfstate` files).
- [ ] Execute `terraform destroy` against live Azure test resources after `az login` and verify removal via Azure CLI.

---

## 🔄 How `terraform destroy` Works (Reverse Dependency Order)

Just as Terraform builds a Directed Acyclic Graph (DAG) to **create** parent resources before child resources, `terraform destroy` traverses that exact graph **in reverse**:

```mermaid
flowchart LR
    subgraph Create["terraform apply (Creation Order)"]
        direction LR
        C1["1. Resource Group"] --> C2["2. VNet & NSG"] --> C3["3. Subnet"]
    end

    subgraph Destroy["terraform destroy (Reverse Order)"]
        direction LR
        D1["1. Subnet"] --> D2["2. VNet & NSG"] --> D3["3. Resource Group"]
    end
```

1. **Subnet** (`azurerm_subnet.teardown_subnet`) is deleted first because it depends on the VNet.
2. **VNet & NSG** (`azurerm_virtual_network.teardown_vnet`, `azurerm_network_security_group.teardown_nsg`) are deleted next in parallel.
3. **Resource Group** (`azurerm_resource_group.teardown_rg`) is deleted last once all contained resources are gone.

---

## 🛡️ Safe Teardown Guardrails & Best Practices

### 1. Always Preview Before Destroying (`terraform plan -destroy`)
Never run `terraform destroy -auto-approve` blindly. Always preview the destruction plan first to confirm **only** expected test resources are marked `- destroy`:

```powershell
terraform plan -destroy
```

### 2. Verify Target Workspace & State
Before destroying anything in a multi-environment repo, check which workspace and resources you are targeting:
```powershell
terraform workspace show
terraform state list
```

### 3. Provider-Level Resource Group Protection (`provider.tf`)
In `provider.tf`, we enable a safety check that blocks Terraform from deleting a Resource Group if someone manually created extra resources inside it outside of Terraform:
```hcl
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
```

### 4. Resource-Level Protection (`lifecycle { prevent_destroy }`)
For critical stateful resources (databases, Key Vaults, remote state Storage Accounts), add `prevent_destroy = true` inside a `lifecycle` block:
```hcl
resource "azurerm_resource_group" "teardown_rg" {
  name     = var.resource_group_name
  location = var.location

  lifecycle {
    prevent_destroy = false # Set to true for production stateful resources!
  }
}
```
If `prevent_destroy = true` is set, Terraform will immediately abort `terraform destroy` with a protective error before deleting the resource.

### 5. Targeted Destruction (Single Resource Only)
If you only want to remove **one** specific resource without destroying the entire stack:
```powershell
terraform destroy -target="azurerm_network_security_group.teardown_nsg"
```
> [!WARNING]
> Use `-target` sparingly for troubleshooting or emergency cleanup—always update your `.tf` code afterward so your configuration stays aligned with state.

---

## 💻 Step-by-Step Safe Teardown & Verification Workflow

### Step 1: Authenticate & Inspect Current State
```powershell
az login
cd "day13-destroy-test-resources"
terraform state list
```

### Step 2: Preview the Destruction Plan
```powershell
terraform plan -destroy
```
Confirm the plan summary shows the exact expected count (e.g., `Plan: 0 to add, 0 to change, 4 to destroy.`).

### Step 3: Execute Teardown
```powershell
terraform destroy
```
Type `yes` only after reviewing every `- destroy` resource line.

### Step 4: Verify Complete Cleanup (Both Terraform & Azure)
Never assume teardown succeeded completely—verify from **two** sources:

1. **Verify Terraform State is Empty**:
   ```powershell
   terraform state list
   # Expected output: (empty — zero resources remaining in state)
   ```

2. **Verify Directly in Microsoft Azure (via Azure CLI)**:
   ```powershell
   # Check if the Resource Group still exists
   az group exists --name "rg-day13-teardown-test"
   # Expected output: false

   # Check Day 12 test Resource Group as well
   az group exists --name "rg-day12-zero-cost-test"
   # Expected output: false
   ```

3. **Check for Common Orphaned Resources in Your Subscription**:
   ```powershell
   # Unattached Managed Disks (still incur storage cost!)
   az disk list --query "[?managedBy==null].[name,resourceGroup,diskSizeGb]" --output table

   # Unassociated Public IPs (Standard SKU still incurs hourly cost!)
   az network public-ip list --query "[?ipConfiguration==null].[name,resourceGroup,ipAddress]" --output table
   ```

---

## 📊 Cleanup Verification Log

| Verification Check | Status | Observed Result |
| :--- | :---: | :--- |
| **Workspace `.tfstate` Scan** | ✅ **Verified Clean** | Zero `*.tfstate*` files exist in the repository (`day1`–`day13`) |
| **`day13` Configuration (`init`, `fmt`, `validate`)** | ✅ **Passed** | Initialized (`azurerm v3.117.1`), formatted, and validated |
| **Live Azure Destroy (`terraform destroy`)** | ⏳ **Pending Auth** | No live resources could be destroyed/verified via CLI because Azure CLI refresh token expired (`AADSTS700082`); run `az login` then verify with `az group exists` |

---

## 📋 Commands Reference (Day 13)

| Command | Purpose |
| :--- | :--- |
| `terraform plan -destroy` | Previews everything `terraform destroy` would delete without making changes |
| `terraform destroy` | Destroys all resources tracked in state in reverse dependency order |
| `terraform destroy -target=<addr>` | Destroys only a single specified resource address |
| `terraform state list` | Confirms zero resources remain in Terraform state after cleanup |
| `az group exists --name "<rg>"` | Confirms the Resource Group is completely removed from Azure (`false`) |
| `az disk list --query "[?managedBy==null]"` | Audits subscription for orphaned unattached disks that still bill |

---

## ⏭️ Next Step (Day 14)
Now that we have mastered the full lifecycle (`init` $\rightarrow$ `validate` $\rightarrow$ `fmt` $\rightarrow$ `plan` $\rightarrow$ `apply` $\rightarrow$ `destroy`):  
👉 **Day 14: Managing Multiple Resources with `count` and `for_each`!**
