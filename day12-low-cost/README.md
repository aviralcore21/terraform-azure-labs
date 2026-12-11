# 📅 Day 12: Cost-Aware Test Deployment (`terraform apply` & `terraform destroy`)

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/Azure_Cost-%240.00%2Fmonth-2EA44F?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://azure.microsoft.com/en-us/pricing/calculator/)
[![Day](https://img.shields.io/badge/Day-12_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 12**, we practice **FinOps-first Infrastructure as Code**: deploying a real test infrastructure stack to Microsoft Azure **only after thoroughly analyzing its billing model and cost impact**, verifying the deployed resources, and tearing them down cleanly with `terraform destroy`.

For safe learning with **zero surprise cloud bills**, the configuration in [`test/`](test/) deploys strictly **\$0.00/month Azure resources** (`Resource Group`, `Virtual Network`, `Subnet`, and `Network Security Group`).

---

## 🎯 Day 12 Objectives

- [x] Understand Azure billing models before deploying any resource.
- [x] Select strictly zero-cost / minimal-cost Azure resources for test deployments.
- [x] Tag all test resources with cost-tracking metadata (`CostTier = "Zero-Cost"`, `Environment = "Test"`).
- [x] Initialize and validate the test configuration (`terraform init` & `terraform validate`).
- [ ] Authenticate with Azure (`az login`) and run `terraform apply` to deploy live resources.
- [ ] Verify deployed resources via Azure CLI and tear down cleanly with `terraform destroy`.

---

## 💰 Azure Cost Analysis (Before Deploying)

Before running `terraform apply`, every DevOps engineer should audit the cost of each resource block:

### Resources Deployed in `test/main.tf` (Strictly \$0.00/month)

| Resource Type | Name | Estimated Monthly Cost | Billing Notes |
| :--- | :--- | :---: | :--- |
| `azurerm_resource_group` | `rg-day12-zero-cost-test` | **\$0.00** | Resource Groups are logical containers and are always free |
| `azurerm_virtual_network` | `vnet-day12-test` | **\$0.00** | Base VNet & address space (`10.12.0.0/16`) are free (no peering/VPN gateway attached) |
| `azurerm_subnet` | `snet-day12-test` | **\$0.00** | Subnets incur zero cost |
| `azurerm_network_security_group` | `nsg-day12-test` | **\$0.00** | Standard NSGs & security rules are free (Flow Logs are not enabled) |
| **Total Estimated Cost** | **4 Resources** | **\$0.00 / mo** | **Zero billing risk for testing** |

### ⚠️ Paid Azure Resources to Watch Out For in Future Labs
When expanding beyond Day 12, be aware of resources that begin billing immediately upon `terraform apply`:

| Resource | Approximate Cost Impact | Why It Costs Money |
| :--- | :--- | :--- |
| `azurerm_public_ip` (Standard SKU) | ~\$3.65 / month | Static Standard IPv4 addresses are billed hourly even when unattached |
| `azurerm_linux_virtual_machine` (`Standard_B1s`) | ~\$7.50+ / month | Billed for compute hours + attached OS Managed Disk storage |
| `azurerm_managed_disk` (Standard SSD / Premium) | ~\$1.50 – \$20+ / month | Billed for provisioned disk capacity even while the VM is stopped |
| `azurerm_nat_gateway` | ~\$32+ / month + data | Fixed hourly gateway charge plus per-GB data processing |
| `azurerm_lb` (Standard Load Balancer) | ~\$18+ / month | Fixed hourly rule/gateway cost |

> [!TIP]
> **Golden Rule of Cloud Learning**: Always run `terraform destroy` as soon as you finish testing paid resources, and set up **Azure Cost Management Budgets & Alerts** on your subscription.

---

## 🏗️ Test Architecture (`day12-low-cost/test/`)

```mermaid
flowchart TD
    RG["azurerm_resource_group.test_rg\n(rg-day12-zero-cost-test | $0.00)"]
    VNET["azurerm_virtual_network.test_vnet\n(vnet-day12-test | 10.12.0.0/16 | $0.00)"]
    SUB["azurerm_subnet.test_subnet\n(snet-day12-test | 10.12.1.0/24 | $0.00)"]
    NSG["azurerm_network_security_group.test_nsg\n(nsg-day12-test | DenyAllInboundTest | $0.00)"]

    RG --> VNET
    RG --> NSG
    VNET --> SUB
```

---

## 💻 Deployment & Verification Steps

### 1. Navigate to the Test Directory & Authenticate
```powershell
cd "day12-low-cost\test"
az login
az account show --output table
```

### 2. Initialize, Format & Validate
```powershell
terraform init
terraform fmt -check
terraform validate
```

### 3. Preview & Deploy (`terraform plan` & `terraform apply`)
```powershell
# Preview the 4 zero-cost additions
terraform plan "-out=test.tfplan"

# Deploy to Azure
terraform apply "test.tfplan"
```

### 4. Verify Deployed Resources in Azure
After `terraform apply` completes, verify both Terraform state and live Azure ARM state:

```powershell
# Inspect outputs from Terraform
terraform output

# List tracked resources in local state
terraform state list

# Query live Azure Resource Group and resources via Azure CLI
az group show --name "rg-day12-zero-cost-test" --output table
az resource list --resource-group "rg-day12-zero-cost-test" --output table
```

### 5. Clean Up After Verification (`terraform destroy`)
Even though these 4 resources cost **\$0.00/month**, always practice clean teardown hygiene:

```powershell
terraform destroy
```
Verify the Resource Group is gone:
```powershell
az group exists --name "rg-day12-zero-cost-test"
# Expected output: false
```

---

## 📊 Deployment Result Log

| Step / Check | Status | Observed Output / Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` and generated `.terraform.lock.hcl` |
| **`terraform fmt -check`** | ✅ **Passed** | All `.tf` files conform to canonical HCL formatting |
| **`terraform validate`** | ✅ **Passed** | `Success! The configuration is valid.` |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (previous Azure CLI refresh token expired: `AADSTS700082`) |
| **`terraform destroy`** | ⏳ **Pending** | Run immediately after verifying live Azure deployment |

> [!CAUTION]
> **Security Reminder**: Running `terraform apply` creates `terraform.tfstate` and `terraform.tfstate.backup` locally inside `day12-low-cost/test/`. Never commit state files or `.tfplan` files to Git (both are blocked by the root `.gitignore`).

---

## 📋 Commands Reference (Day 12)

| Command | Purpose |
| :--- | :--- |
| `terraform apply "test.tfplan"` | Applies the saved execution plan to create real Azure resources |
| `terraform output` | Displays exported resource IDs and names after apply |
| `terraform state list` | Lists all resources currently tracked in `terraform.tfstate` |
| `az resource list -g <rg> -o table` | Verifies provisioned resources directly from Azure Resource Manager |
| `terraform destroy` | Destroys all resources managed by the current configuration |

---

## ⏭️ Next Step (Day 13)
Now that we understand cost-safe deployments and the apply/destroy lifecycle:  
👉 **Day 13: Managing Resource Dependencies (`depends_on` vs. Implicit Dependencies)!**
