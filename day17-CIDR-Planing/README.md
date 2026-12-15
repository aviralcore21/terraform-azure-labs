# 📅 Day 17: Creating Subnets Inside a VNet & Mastering CIDR Planning

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure Subnet](https://img.shields.io/badge/Azure-Subnets_%26_CIDR-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet)
[![Cost](https://img.shields.io/badge/Estimated_Cost-%240.00%2Fmo-2EA44F?style=for-the-badge)](https://azure.microsoft.com/en-us/pricing/details/virtual-network/)
[![Day](https://img.shields.io/badge/Day-17_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 17**, we dive deep into **creating Subnets (`azurerm_subnet`) inside an Azure Virtual Network** and mastering **CIDR (Classless Inter-Domain Routing) planning**.

Poor IP planning is one of the hardest mistakes to undo in cloud engineering—overlapping CIDRs break VNet Peering and VPN connections, while undersized subnets run out of IP addresses and force full environment rebuilds. Here, we implement **Variable-Length Subnet Masking (VLSM)** programmatically using Terraform's built-in **`cidrsubnet()`** function.

---

## 🎯 Day 17 Objectives

- [x] Create standalone `azurerm_subnet` resources linked to an `azurerm_virtual_network`.
- [x] Understand CIDR notation (`IP/Prefix`), network bits vs. host bits, and subnet math.
- [x] Account for **Azure's 5 reserved IP addresses** in every subnet.
- [x] Apply **Variable-Length Subnet Masking (VLSM)** to right-size `/24`, `/25`, and `/26` subnets.
- [x] Calculate non-overlapping subnet CIDRs dynamically with `cidrsubnet(prefix, newbits, netnum)`.
- [x] Understand Azure special subnet naming & size requirements (`AzureBastionSubnet`, `GatewaySubnet`).

---

## 🗺️ Subnet Architecture & IP Allocation Map

```mermaid
flowchart TD
    VNET["Parent VNet: vnet-day17-cidr\nAddress Space: 10.17.0.0/16 (65,536 total IPs)"]
    VNET --> S1["snet-frontend\n10.17.1.0/24\n256 total | 251 usable IPs"]
    VNET --> S2["snet-backend\n10.17.2.0/24\n256 total | 251 usable IPs"]
    VNET --> S3["snet-database\n10.17.3.0/25\n128 total | 123 usable IPs"]
    VNET --> S4["AzureBastionSubnet\n10.17.4.0/26\n64 total | 59 usable IPs"]
```

---

## 🧮 CIDR Planning Fundamentals

### 1. How CIDR Notation Works
An IPv4 address has **32 bits**. In `10.17.0.0/16`:
- **`/16`** means the **first 16 bits** (`10.17`) identify the **Network** (fixed).
- The remaining **`32 - 16 = 16` bits** identify **Hosts** inside that network.
- Total IP addresses = $2^{(32 - \text{prefix})} = 2^{16} = 65,536$ IPs.

### 2. Azure Reserved IPs & Subnet Size Reference Table
In **every Azure subnet**, Microsoft reserves **5 IP addresses** (`.0`, `.1`, `.2`, `.3`, and the last broadcast IP). Always subtract 5 when sizing workloads:

| CIDR Prefix | Subnet Mask | Total IPs ($2^{32-n}$) | Azure Reserved | **Usable Host IPs** | Typical Azure Use Case |
| :---: | :--- | :---: | :---: | :---: | :--- |
| **`/16`** | `255.255.0.0` | 65,536 | 5* | 65,531* | Enterprise VNet address space |
| **`/22`** | `255.255.252.0` | 1,024 | 5 | **1,019** | AKS (Kubernetes) Pod/Node subnets (Azure CNI) |
| **`/24`** | `255.255.255.0` | 256 | 5 | **251** | Standard Web / App / Workload tiers |
| **`/25`** | `255.255.255.128` | 128 | 5 | **123** | Medium Backend / Database tiers |
| **`/26`** | `255.255.255.192` | 64 | 5 | **59** | Minimum size for `AzureBastionSubnet` & `AzureFirewallSubnet` |
| **`/27`** | `255.255.255.224` | 32 | 5 | **27** | Recommended minimum for `GatewaySubnet` (VPN/ExpressRoute) |
| **`/28`** | `255.255.255.240` | 16 | 5 | **11** | Private Endpoints / small service subnets |
| **`/29`** | `255.255.255.248` | 8 | 5 | **3** | **Smallest supported subnet in Azure** (very limited growth) |

*\*Subnets are normally carved into `/24`–`/29` blocks inside a `/16` VNet.*

### 3. Five Golden Rules of Azure CIDR Planning
1. **Never Overlap Address Spaces**: Ensure `dev` (`10.17.0.0/16`), `prod` (`10.20.0.0/16`), and on-premises offices (`192.168.0.0/16`) use unique ranges so future VNet Peering or Site-to-Site VPNs work without NAT hacks.
2. **Use Private RFC 1918 Ranges Only**:
   - `10.0.0.0/8` (`10.0.0.0` – `10.255.255.255`) — Best for large multi-region cloud environments.
   - `172.16.0.0/12` (`172.16.0.0` – `172.31.255.255`) — Great for isolated environments or lab spokes.
   - `192.168.0.0/16` (`192.168.0.0` – `192.168.255.255`) — Often already used by home/office routers (avoid for cloud if VPNing from home!).
3. **Leave Contiguous Room for Expansion**: Don't pack subnets tightly without gaps if a tier might need to double or if you plan to add `AzureBastionSubnet` later.
4. **Right-Size via VLSM**: Give Web/App tiers `/24` (251 IPs), Database tiers `/25` (123 IPs), and Bastion `/26` (59 IPs) instead of wasting entire `/24` blocks on small services.
5. **Respect Reserved Service Subnet Names**:
   - `AzureBastionSubnet` — Exact name required, **$\ge$ `/26`**.
   - `GatewaySubnet` — Exact name required, **$\ge$ `/27`** recommended.
   - `AzureFirewallSubnet` — Exact name required, **$\ge$ `/26`**.

---

## ⚙️ Programmatic Subnets with Terraform `cidrsubnet()`

Rather than hardcoding subnet prefixes by hand, Terraform provides **`cidrsubnet(prefix, newbits, netnum)`**:

- **`prefix`**: Base CIDR block (e.g., `"10.17.0.0/16"`).
- **`newbits`**: How many bits to add to the prefix length (`16 + 8 = /24`, `16 + 9 = /25`, `16 + 10 = /26`).
- **`netnum`**: Zero-indexed subnet number within the new prefix size.

### Used in `main.tf`:

```hcl
locals {
  frontend_subnet_cidr = cidrsubnet(var.vnet_cidr, 8, 1)  # 10.17.1.0/24
  backend_subnet_cidr  = cidrsubnet(var.vnet_cidr, 8, 2)  # 10.17.2.0/24
  db_subnet_cidr       = cidrsubnet(var.vnet_cidr, 9, 6)  # 10.17.3.0/25
  bastion_subnet_cidr  = cidrsubnet(var.vnet_cidr, 10, 16) # 10.17.4.0/26
}
```

### Verification via `terraform console`:
| Expression | Computed CIDR | Address Range | Usable IPs |
| :--- | :--- | :--- | :---: |
| `cidrsubnet("10.17.0.0/16", 8, 1)` | `"10.17.1.0/24"` | `10.17.1.0` – `10.17.1.255` | 251 |
| `cidrsubnet("10.17.0.0/16", 8, 2)` | `"10.17.2.0/24"` | `10.17.2.0` – `10.17.2.255` | 251 |
| `cidrsubnet("10.17.0.0/16", 9, 6)` | `"10.17.3.0/25"` | `10.17.3.0` – `10.17.3.127` | 123 |
| `cidrsubnet("10.17.0.0/16", 10, 16)` | `"10.17.4.0/26"` | `10.17.4.0` – `10.17.4.63` | 59 |

---

## ⚠️ Important Best Practice: Standalone `azurerm_subnet` vs. Inline `subnet {}`

In Terraform's `azurerm` provider, there are two ways to create subnets—**always prefer standalone `azurerm_subnet` resources**:

- ✅ **Recommended (`azurerm_subnet` resource)**: Independently addressable (`azurerm_subnet.frontend.id`), easy to attach NSGs/Route Tables, and supports `for_each` cleanly.
- ❌ **Avoid mixing**: Never define inline `subnet { ... }` inside `azurerm_virtual_network` at the same time as standalone `azurerm_subnet` resources—they will overwrite each other on every `terraform apply`.

---

## 💻 How to Run & Verify

```powershell
cd "day17-CIDR-Planing"

# 1. Initialize, format & validate
terraform init
terraform fmt -check
terraform validate

# 2. Test CIDR math interactively in Terraform Console
terraform console
> cidrsubnet("10.17.0.0/16", 8, 1)

# 3. Deploy & verify in Azure (after az login)
az login
terraform plan "-out=subnet.tfplan"
terraform apply "subnet.tfplan"

# 4. Inspect outputs & Azure CLI subnet list
terraform output
az network vnet subnet list --resource-group "rg-day17-cidr-demo" --vnet-name "vnet-day17-cidr" --output table

# 5. Clean up
terraform destroy
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Validated `cidrsubnet()` expressions and subnet resources |
| **`terraform console`** | ✅ **Passed** | Verified all 4 `cidrsubnet()` calculations exact output |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 18)
Now that our VNet and subnets are properly planned and segmented:  
👉 **Day 18: Securing Subnets with Network Security Groups (NSGs) & Security Rules!**
