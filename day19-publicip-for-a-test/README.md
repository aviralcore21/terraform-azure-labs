# 📅 Day 19: Azure Public IP (`azurerm_public_ip`) — Allocation Methods & SKUs

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure Public IP](https://img.shields.io/badge/Azure-Public_IP-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip)
[![Cost](https://img.shields.io/badge/Estimated_Cost-~%243.65%2Fmo_(Destroy_After_Test)-yellow?style=for-the-badge)](https://azure.microsoft.com/en-us/pricing/details/ip-addresses/)
[![Day](https://img.shields.io/badge/Day-19_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 19**, we configure an **Azure Public IP address (`azurerm_public_ip`)** for a test resource and examine its two most important architectural settings: **Allocation Method** (`Static` vs. `Dynamic`) and **SKU** (`Standard` vs. `Basic`).

A Public IP allows Azure resources—such as a Virtual Machine's Network Interface (NIC), an Application Gateway, a Load Balancer, Azure Bastion, or a NAT Gateway—to communicate directly with the public Internet.

---

## 🎯 Day 19 Objectives

- [x] Provision an `azurerm_public_ip` using Terraform (`Standard` SKU, `Static` allocation).
- [x] Understand the difference between **`Static`** and **`Dynamic`** IP allocation.
- [x] Compare **`Standard`** vs. **`Basic`** SKUs (and understand Microsoft's Basic SKU retirement).
- [x] Add a Terraform `lifecycle { precondition }` guardrail preventing invalid SKU/allocation combinations.
- [x] Configure optional DNS labeling (`domain_name_label`) and zone redundancy (`zones`).
- [x] Understand the hourly billing model for Standard Public IPs and clean up promptly.

---

## 🔀 Allocation Methods Explained (`Static` vs. `Dynamic`)

`allocation_method` controls **when** Azure assigns an IP address and **whether it stays constant** across VM restarts/deallocations.

```mermaid
flowchart TD
    A["allocation_method"] --> S["Static (Recommended & Standard)"]
    A --> D["Dynamic (Legacy Basic SKU only)"]

    S --> S1["IP assigned immediately at creation"]
    S --> S2["IP NEVER changes if VM is stopped/deallocated"]
    S --> S3["Available immediately in 'terraform output'"]

    D --> D1["IP NOT assigned until attached to a running VM/NIC"]
    D --> D2["IP may change whenever VM is deallocated"]
    D --> D3["Incompatible with Standard SKU"]
```

| Feature | `Static` Allocation | `Dynamic` Allocation |
| :--- | :--- | :--- |
| **When IP is Assigned** | Immediately when `azurerm_public_ip` is created | Only after attached to a started resource (NIC/LB) |
| **Persistence Across VM Stop** | **Retained permanently** until the Public IP is deleted | **Released** when VM is deallocated; a new IP is assigned on restart |
| **`terraform output` Value** | Immediately shows the real IPv4 address | Shows empty/null until attached and started |
| **Required By** | **Standard SKU**, DNS A-records, Firewall allowlists, TLS endpoints | Legacy Basic SKU only |

---

## 🏷️ Public IP SKUs Explained (`Standard` vs. `Basic`)

> [!IMPORTANT]
> **Azure Lifecycle Update**: Microsoft **retired the Basic SKU Public IP on September 30, 2025**. All new production and test deployments should use **`sku = "Standard"`**.

| Feature | `Standard` SKU *(Recommended)* | `Basic` SKU *(Legacy / Retired)* |
| :--- | :--- | :--- |
| **Supported Allocation** | **`Static` only** | `Static` or `Dynamic` |
| **Default Security Posture** | **Secure by default (Closed)** — requires an NSG rule to allow inbound traffic | **Open by default** — inbound traffic allowed unless blocked by an NSG |
| **Availability Zones** | **Zone-redundant** (`zones = ["1", "2", "3"]`) or zonal | Non-zonal only |
| **Compatible Services** | Standard Load Balancer, NAT Gateway, Azure Firewall, Bastion, Standard VMs | Basic Load Balancer only |
| **Routing Preference / Tier** | Supports `Regional` and `Global` (`sku_tier`) | `Regional` only |
| **SLA** | 99.99% SLA | No SLA |

---

## ⚙️ Key Configuration Arguments (`main.tf`)

```hcl
resource "azurerm_public_ip" "test_pip" {
  name                    = var.public_ip_name
  resource_group_name     = azurerm_resource_group.pip_rg.name
  location                = azurerm_resource_group.pip_rg.location
  sku                     = var.sku                 # "Standard"
  sku_tier                = "Regional"              # "Regional" or "Global"
  allocation_method       = var.allocation_method   # "Static"
  ip_version              = "IPv4"                  # "IPv4" or "IPv6"
  domain_name_label       = var.domain_name_label   # Creates <label>.<region>.cloudapp.azure.com
  idle_timeout_in_minutes = 4                       # TCP idle timeout (4 to 30 mins)
  zones                   = ["1", "2", "3"]         # Zone-redundant across 3 AZs
}
```

### Guardrail Added in `main.tf` (`precondition`):
If someone tries to override `allocation_method = "Dynamic"` while keeping `sku = "Standard"`, Terraform catches the mismatch before calling Azure:
```hcl
lifecycle {
  precondition {
    condition     = !(var.sku == "Standard" && var.allocation_method != "Static")
    error_message = "Azure Standard SKU Public IPs strictly require allocation_method = 'Static'."
  }
}
```

---

## 💰 Cost Awareness (Important!)

Unlike Resource Groups, VNets, and NSGs (which are \$0.00), **Standard Static Public IPs incur an hourly charge**—even when **not attached** to any VM!

| Resource | Approximate Cost | Notes |
| :--- | :---: | :--- |
| `azurerm_public_ip` (`Standard`, `Static`) | **~\$0.005 / hour** (~\$3.65 / month) | Billed continuously from creation until `terraform destroy` |

> [!CAUTION]
> Always run `terraform destroy` immediately after testing Public IP creation so you do not leave an unattached Standard IP billing on your subscription!

---

## 💻 How to Run & Verify

```powershell
cd "day19-publicip-for-a-test"

# 1. Initialize, format & validate
terraform init
terraform fmt -check
terraform validate

# 2. Authenticate, preview & deploy (remember to destroy after testing!)
az login
terraform plan "-out=pip.tfplan"
terraform apply "pip.tfplan"

# 3. Inspect the allocated IP & FQDN immediately (Static allocation!)
terraform output
terraform output -raw public_ip_address
terraform output -raw public_ip_fqdn

# 4. Verify via Azure CLI
az network public-ip show --resource-group "rg-day19-pip-demo" --name "pip-day19-test" --output table

# 5. Clean up promptly to stop hourly billing
terraform destroy
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Validated Standard SKU, Static allocation, and `precondition` |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 20)
Now that we have a VNet, Subnet, NSG, and Public IP ready:  
👉 **Day 20: Creating a Network Interface Card (NIC) & Connecting All Networking Components to a Linux VM!**
