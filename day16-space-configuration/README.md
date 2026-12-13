# 📅 Day 16: Azure Virtual Network (`azurerm_virtual_network`) — Address Space & Configuration

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure VNet](https://img.shields.io/badge/Azure-Virtual_Network-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network)
[![Cost](https://img.shields.io/badge/Estimated_Cost-%240.00%2Fmo-2EA44F?style=for-the-badge)](https://azure.microsoft.com/en-us/pricing/details/virtual-network/)
[![Day](https://img.shields.io/badge/Day-16_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 16**, we design and configure an **Azure Virtual Network (VNet)** using Terraform (`azurerm_virtual_network` + `azurerm_subnet`), with a deep focus on **CIDR address space planning**, **subnet segmentation**, **DNS configuration**, and **Azure IP reservation rules**.

An Azure Virtual Network is the fundamental building block for private networking in Azure—enabling Azure resources (VMs, AKS clusters, App Services, databases) to communicate securely with each other, the internet, and on-premises networks.

---

## 🎯 Day 16 Objectives

- [x] Provision an `azurerm_virtual_network` inside a dedicated Resource Group.
- [x] Validate IPv4 CIDR syntax in `variables.tf` using `can(cidrhost(...))`.
- [x] Segment the VNet into three non-overlapping tier subnets (`snet-web`, `snet-app`, `snet-data`) via `for_each`.
- [x] Understand RFC 1918 private IP ranges and Azure's 5 reserved IPs per subnet.
- [x] Document all configuration arguments, address space math, inputs, and outputs.

---

## 🗺️ Network Architecture & Topology

```mermaid
flowchart TD
    RG["Resource Group\nrg-day16-vnet-demo (East US)"] --> VNET["Virtual Network: vnet-day16-core\nAddress Space: 10.16.0.0/16 (65,536 IPs)\nDNS: Azure-Provided DNS"]
    VNET --> S1["snet-web\n10.16.1.0/24\n(251 usable IPs)"]
    VNET --> S2["snet-app\n10.16.2.0/24\n(251 usable IPs)"]
    VNET --> S3["snet-data\n10.16.3.0/24\n(251 usable IPs)"]
```

---

## 🌐 Address Space & CIDR Planning Explained

### 1. VNet Address Space (`10.16.0.0/16`)
We allocate an **RFC 1918 private IPv4 block** (`10.16.0.0/16`):

| Parameter | Value | Explanation |
| :--- | :--- | :--- |
| **CIDR Block** | `10.16.0.0/16` | Class A private range (`10.0.0.0/8` family) |
| **IP Range** | `10.16.0.0` – `10.16.255.255` | First two octets (`10.16`) are fixed; last two octets vary |
| **Total IP Addresses** | `65,536` ($2^{16}$) | Provides room for up to 256 `/24` subnets |
| **Why Non-Overlapping Matters** | Unique per connected network | VNets that will be peered (Hub-and-Spoke) or linked to on-prem VPNs **must never overlap** |

### 2. Subnet Segmentation & Azure Reserved IPs
Each subnet carves a `/24` range (`256` total IPs) out of `10.16.0.0/16`.  
**Important Azure Rule:** Azure reserves **5 IP addresses** in every subnet—leaving `256 - 5 = 251` usable host IPs in a `/24` subnet:

| Offset (Example in `10.16.1.0/24`) | Purpose |
| :--- | :--- |
| `.0` (`10.16.1.0`) | Network address |
| `.1` (`10.16.1.1`) | Reserved by Azure for the default gateway |
| `.2`, `.3` (`10.16.1.2`, `.3`) | Reserved by Azure to map Azure DNS IPs to the VNet space |
| `.255` (`10.16.1.255`) | Network broadcast address |

### 3. Subnet Allocation Plan

| Subnet Name | CIDR Prefix | Total IPs | Usable IPs | Intended Tier |
| :--- | :--- | :---: | :---: | :--- |
| `snet-web` | `10.16.1.0/24` | 256 | **251** | Public-facing web servers / Reverse proxies |
| `snet-app` | `10.16.2.0/24` | 256 | **251** | Application servers / APIs / Containers |
| `snet-data` | `10.16.3.0/24` | 256 | **251** | Databases / Private Endpoints |
| *Remaining Space* | `10.16.4.0` – `10.16.255.0` | 64,768 | — | Reserved for future growth (e.g., `AzureBastionSubnet`, `GatewaySubnet`) |

---

## ⚙️ Configuration Details (`main.tf`)

```hcl
resource "azurerm_virtual_network" "core_vnet" {
  name                = var.vnet_name
  location            = azurerm_resource_group.vnet_rg.location
  resource_group_name = azurerm_resource_group.vnet_rg.name
  address_space       = var.address_space
  dns_servers         = length(var.dns_servers) > 0 ? var.dns_servers : null

  tags = var.tags
}
```

### Key Configuration Settings:
- **`address_space`**: Accepts a `list(string)`, meaning a single VNet can span multiple non-contiguous CIDR blocks if needed. Validated in `variables.tf` using `can(cidrhost(cidr, 0))` so invalid CIDRs fail immediately during `terraform validate` / `plan`.
- **`dns_servers`**: Uses a conditional expression (`length(var.dns_servers) > 0 ? var.dns_servers : null`). Leaving `dns_servers = []` defaults to **Azure-provided DNS (`168.63.129.16`)**, while providing IPs overrides it with custom DNS servers (such as Active Directory DNS or Azure Private DNS Resolver).
- **`azurerm_subnet.subnets` (`for_each`)**: Iterates cleanly over the `var.subnets` map instead of repeating separate `resource "azurerm_subnet"` blocks.
- **Estimated Monthly Cost**: **\$0.00/month** (VNets and subnets incur zero base charges unless peering traffic, VPN Gateways, or DDoS Protection Plans are enabled).

---

## 📥 Inputs (`variables.tf`)

| Name | Description | Type | Default | Required |
| :--- | :--- | :---: | :--- | :---: |
| `resource_group_name` | Name of the Resource Group hosting the VNet | `string` | `"rg-day16-vnet-demo"` | No |
| `location` | Azure region for the Virtual Network | `string` | `"East US"` | No |
| `vnet_name` | Name of the Azure Virtual Network | `string` | `"vnet-day16-core"` | No |
| `address_space` | List of valid IPv4 CIDR blocks for the VNet | `list(string)` | `["10.16.0.0/16"]` | No |
| `dns_servers` | Optional custom DNS server IPs | `list(string)` | `[]` | No |
| `subnets` | Map of subnet names to CIDR prefix objects | `map(object(...))` | `snet-web`, `snet-app`, `snet-data` | No |
| `tags` | Governance tags applied to RG and VNet | `map(string)` | `{ Day = "16", ... }` | No |

## 📤 Outputs (`outputs.tf`)

| Name | Description |
| :--- | :--- |
| `vnet_id` | Fully qualified Azure Resource Manager ID of the Virtual Network |
| `vnet_name` | Name of the Virtual Network |
| `vnet_guid` | Azure-assigned GUID of the Virtual Network |
| `vnet_address_space` | Configured CIDR address space(s) |
| `subnet_ids` | Map of subnet names (`snet-web`, `snet-app`, `snet-data`) to their Resource IDs |

---

## 💻 How to Run & Verify

```powershell
cd "day16-space-configuration"

# 1. Initialize, format check & validate
terraform init
terraform fmt -check
terraform validate

# 2. Authenticate & deploy (when ready)
az login
terraform plan "-out=vnet.tfplan"
terraform apply "vnet.tfplan"

# 3. Verify VNet and Subnets in Azure
terraform output
az network vnet show --resource-group "rg-day16-vnet-demo" --name "vnet-day16-core" --output table
az network vnet subnet list --resource-group "rg-day16-vnet-demo" --vnet-name "vnet-day16-core" --output table

# 4. Clean up
terraform destroy
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Validated CIDR constraints, `for_each`, and AzureRM schema |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 17)
Now that we have a segmented Virtual Network with subnets:  
👉 **Day 17: Securing Subnets with Network Security Groups (NSGs) & Security Rules!**
