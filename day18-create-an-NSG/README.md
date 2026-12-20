# 📅 Day 18: Azure Network Security Groups (NSG) — Safe Rules & Inbound/Outbound Traffic

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure NSG](https://img.shields.io/badge/Azure-Network_Security_Group-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group)
[![Cost](https://img.shields.io/badge/Estimated_Cost-%240.00%2Fmo-2EA44F?style=for-the-badge)](https://azure.microsoft.com/en-us/pricing/details/virtual-network/)
[![Day](https://img.shields.io/badge/Day-18_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 18**, we create an **Azure Network Security Group (`azurerm_network_security_group`)**, attach it to a subnet (`azurerm_subnet_network_security_group_association`), and configure **least-privilege, safe inbound and outbound rules** (`azurerm_network_security_rule`).

An **NSG** acts as a **virtual stateful firewall** at Layer 3/4 (IP, Port, Protocol) that filters network traffic entering and leaving Azure Virtual Network resources.

---

## 🎯 Day 18 Objectives

- [x] Provision an `azurerm_network_security_group` and associate it with an `azurerm_subnet`.
- [x] Create safe, least-privilege **Inbound** and **Outbound** security rules.
- [x] Enforce a Terraform `validation` guardrail blocking dangerous wildcard SSH (`0.0.0.0/0` or `*`).
- [x] Understand **5-tuple rule evaluation**, **Priority numbers (`100`–`4096`)**, and **Stateful inspection**.
- [x] Understand **Azure Default Security Rules** (`65000`, `65001`, `65500`) and **Service Tags**.

---

## 🛡️ Architecture & Traffic Flow

```mermaid
flowchart LR
    INT["🌐 Internet / Admin IP"] -->|Inbound Traffic| INB["Inbound NSG Rules\n100: Allow HTTPS (443)\n110: Allow SSH (Admin IP Only)\n65500: DenyAllInBound"]
    INB --> SUB["📦 Protected Subnet\nsnet-day18-app (10.18.1.0/24)"]
    SUB -->|Outbound Traffic| OUT["Outbound NSG Rules\n100: Allow Azure Storage (443)\n4000: Deny General Internet\n65000: AllowVnetOutBound"]
    OUT --> AZ["☁️ Azure Storage / VNet"]
```

> [!IMPORTANT]
> Creating an NSG alone does nothing until you attach it to a **Subnet** or a **Network Interface (NIC)** using `azurerm_subnet_network_security_group_association`. Associating at the **Subnet level** is the recommended standard for clean, centralized control.

---

## 🔍 Understanding Inbound vs. Outbound Rules

### 1. How NSGs Evaluate Traffic (The 5-Tuple & Priority)
Every rule evaluates traffic using **5 properties (the 5-tuple)**:
1. **Source IP / Service Tag**
2. **Source Port**
3. **Destination IP / Service Tag**
4. **Destination Port**
5. **Protocol** (`Tcp`, `Udp`, `Icmp`, or `*`)

**Evaluation Rule:** Azure evaluates rules from **lowest priority number to highest (`100` $\rightarrow$ `4096` $\rightarrow$ `65000+`)**. **First match wins**—processing stops immediately once a rule matches!

---

### 2. Inbound Rules (`direction = "Inbound"`)
Inbound rules filter **new connections entering** your subnet or VM from outside (e.g., users connecting over HTTPS, or an admin connecting over SSH).

#### Safe Inbound Rules Configured in `main.tf`:

| Rule Name | Priority | Action | Protocol / Port | Source | Destination | Why It Is Safe |
| :--- | :---: | :---: | :--- | :--- | :--- | :--- |
| **`AllowHTTPSInbound`** | `100` | **Allow** | TCP `443` | `Internet` | `10.18.1.0/24` | Allows encrypted HTTPS only (never unencrypted HTTP `80` unless redirecting) |
| **`AllowSSHFromTrustedAdmin`** | `110` | **Allow** | TCP `22` | `203.0.113.10/32` | `10.18.1.0/24` | Restricts SSH strictly to a single trusted admin IP (`/32`), **never `0.0.0.0/0`** |

> [!CAUTION]
> **Never expose SSH (Port 22) or RDP (Port 3389) to `*` or `0.0.0.0/0`!** Automated bots continuously scan public IPs for open management ports. Our `variables.tf` enforces a `validation` block that immediately rejects `*` or `0.0.0.0/0`.

---

### 3. Outbound Rules (`direction = "Outbound"`)
Outbound rules filter **new connections initiated by your Azure resources** leaving the subnet (e.g., a VM calling an API, downloading OS patches, or writing blobs to Azure Storage).

#### Safe Outbound Rules Configured in `main.tf`:

| Rule Name | Priority | Action | Protocol / Port | Source | Destination | Why It Is Safe |
| :--- | :---: | :---: | :--- | :--- | :--- | :--- |
| **`AllowAzureStorageOutbound`** | `100` | **Allow** | TCP `443` | `10.18.1.0/24` | `Storage` *(Service Tag)* | Allows secure HTTPS only to official Azure Storage endpoints |
| **`DenyInternetOutbound`** | `4000` | **Deny** | `*` (All) | `10.18.1.0/24` | `Internet` *(Service Tag)* | Prevents compromised workloads from exfiltrating data to arbitrary internet hosts |

---

### 4. Stateful Inspection (Why Return Traffic Works Automatically)
Azure NSGs are **stateful**:
- If an **Inbound** rule allows a user's browser request on TCP `443`, the **return response packets** going back out to that user are **automatically allowed**—even if you added `DenyInternetOutbound` at priority `4000`!
- Similarly, if an **Outbound** rule allows a VM to connect to `Storage` on TCP `443`, the **inbound response packets** from Azure Storage are automatically permitted back in.

---

### 5. Azure Built-In Default Rules (Cannot Be Deleted)
Every new NSG automatically includes 6 default rules at priorities `65000`–`65500`. You cannot delete them, **but you can override them** with lower priority numbers (`100`–`4096`), just as our `DenyInternetOutbound` (`4000`) overrides `AllowInternetOutBound` (`65001`):

#### Default Inbound Rules:
| Priority | Name | Action | Effect |
| :---: | :--- | :---: | :--- |
| `65000` | `AllowVnetInBound` | Allow | Allows all traffic between subnets inside the same VNet (and peered VNets) |
| `65001` | `AllowAzureLoadBalancerInBound` | Allow | Allows Azure Load Balancer health probes |
| `65500` | `DenyAllInBound` | Deny | Implicit deny-all catch-all at the end (Zero Trust baseline) |

#### Default Outbound Rules:
| Priority | Name | Action | Effect |
| :---: | :--- | :---: | :--- |
| `65000` | `AllowVnetOutBound` | Allow | Allows outbound traffic within the VNet |
| `65001` | `AllowInternetOutBound` | Allow | Allows outbound traffic to the Internet unless explicitly denied (e.g. our rule `4000`) |
| `65500` | `DenyAllOutBound` | Deny | Fallback deny-all |

---

## 🏷️ What Are Azure Service Tags?

Instead of manually maintaining hundreds of Microsoft IP ranges that change weekly, use **Service Tags** in `source_address_prefix` or `destination_address_prefix`:
- **`Internet`**: Any public IP space outside the VNet.
- **`VirtualNetwork`**: The VNet address space plus connected peered/VPN networks.
- **`AzureLoadBalancer`**: Azure's infrastructure health probe IP (`168.63.129.16`).
- **`Storage` / `Sql` / `AzureKeyVault`**: Official Microsoft-managed IP prefixes for those PaaS services.

---

## 💡 Best Practice: Inline `security_rule {}` vs. Standalone `azurerm_network_security_rule`

- ✅ **Standalone `azurerm_network_security_rule` (used in `main.tf`)**: Clean Git diffs, modular rule management, and zero risk of rule deletion conflicts when modules add/remove individual rules.
- ⚠️ **Avoid mixing**: Never use both inline `security_rule {}` inside `azurerm_network_security_group` and standalone `azurerm_network_security_rule` resources for the same NSG—they overwrite each other!

---

## 💻 How to Run & Verify

```powershell
cd "day18-create-an-NSG"

# 1. Initialize, format & validate
terraform init
terraform fmt -check
terraform validate

# 2. Test the security validation guardrail (should fail safely!)
terraform plan -var="allowed_admin_cidr=0.0.0.0/0"

# 3. Deploy & verify in Azure (after az login)
az login
terraform plan "-out=nsg.tfplan"
terraform apply "nsg.tfplan"

# 4. Inspect NSG & effective rules via Azure CLI
az network nsg show --resource-group "rg-day18-nsg-demo" --name "nsg-day18-app" --output table
az network nsg rule list --resource-group "rg-day18-nsg-demo" --nsg-name "nsg-day18-app" --include-default --output table

# 5. Clean up
terraform destroy
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Validated NSG, rules, subnet association, and CIDR guardrails |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 19)
Now that our network and NSG security layers are ready:  
👉 **Day 19: Provisioning a Public IP & Network Interface Card (NIC) or Linux Virtual Machine!**
