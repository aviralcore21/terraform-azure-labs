# 📅 Day 20: Azure Network Interface (`azurerm_network_interface`) & Subnet/NSG Associations

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure NIC](https://img.shields.io/badge/Azure-Network_Interface-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface)
[![Cost](https://img.shields.io/badge/Estimated_Cost-%240.00%2Fmo-2EA44F?style=for-the-badge)](https://azure.microsoft.com/en-us/pricing/details/virtual-network/)
[![Day](https://img.shields.io/badge/Day-20_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 20**, we bring together all previous networking building blocks—**VNet**, **Subnet**, **NSG**, and optional **Public IP**—by creating an **Azure Network Interface Card (`azurerm_network_interface`)** and associating it properly with the **Subnet** and **NSG**.

A **Network Interface (NIC)** is the virtual network adapter that enables an Azure Virtual Machine to communicate with its Virtual Network, the Internet, and on-premises networks.

---

## 🎯 Day 20 Objectives

- [x] Provision an `azurerm_network_interface` inside a target `azurerm_subnet`.
- [x] Configure `ip_configuration` (`subnet_id`, `private_ip_address_allocation`, optional `public_ip_address_id`).
- [x] Understand **Subnet-level NSG Association** vs. **NIC-level NSG Association**.
- [x] Learn Azure's **double-NSG packet evaluation order** when both Subnet and NIC NSGs exist.
- [x] Keep the test lab strictly **\$0.00/month** by making Public IP attachment configurable (`attach_public_ip = false`).

---

## 🗺️ Architecture & Component Relationships

```mermaid
flowchart TD
    VNET["VNet: vnet-day20-nic\n(10.20.0.0/16)"] --> SUB["Subnet: snet-day20-workload\n(10.20.1.0/24)"]
    NSG["NSG: nsg-day20-workload\n(HTTPS 443 + Admin SSH 22)"] -.->|"1. Recommended Subnet Association"| SUB
    SUB -->|"Assigns Private IP\n(e.g., 10.20.1.4)"| NIC["NIC: nic-day20-vm01\n(azurerm_network_interface)"]
    PIP["Optional Public IP\n(attach_public_ip = false)"] -.->|"Optional binding"| NIC
    NSG -.->|"2. Optional Per-VM Association"| NIC
```

---

## 🔌 Understanding `ip_configuration` on a NIC

Inside `azurerm_network_interface`, the `ip_configuration` block binds the NIC to a Subnet and defines its IP addressing:

```hcl
resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-day20-vm01"
  location            = azurerm_resource_group.nic_rg.location
  resource_group_name = azurerm_resource_group.nic_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.nic_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.attach_public_ip ? azurerm_public_ip.nic_pip[0].id : null
  }
}
```

### Private IP Allocation (`Dynamic` vs. `Static`):
- **`Dynamic` (Default)**: Azure automatically assigns the next available IP from the subnet's usable range (for `10.20.1.0/24`, the first available VM IP is **`10.20.1.4`** because `.0`–`.3` are reserved by Azure!).
- **`Static`**: You specify an exact IP (e.g., `private_ip_address = "10.20.1.10"`) when a server requires a fixed private IP (like a DNS server or domain controller).

---

## 🛡️ Subnet-Level vs. NIC-Level NSG Association ("As Appropriate")

In Terraform, you associate an NSG using dedicated association resources—**never** attach an NSG only by guessing; choose the level that fits the architecture:

| Association Resource | Scope | When to Use |
| :--- | :--- | :--- |
| **`azurerm_subnet_network_security_group_association`** *(Default Best Practice)* | Protects **every NIC/VM** placed inside the subnet | Standard 3-tier architectures (`web`, `app`, `db`) where all workloads in a tier share the same firewall policy |
| **`azurerm_network_interface_security_group_association`** *(Optional Micro-Segmentation)* | Protects **only one specific NIC** | Rare edge cases where one VM in a shared subnet needs stricter isolation than its neighbors |

### 🔄 Critical Rule: What Happens If BOTH Subnet and NIC Have NSGs?

Azure evaluates **both** NSGs independently—traffic must be explicitly **Allowed by BOTH** to succeed:

```mermaid
flowchart LR
    subgraph Inbound["Inbound Traffic (External ➔ VM)"]
        direction LR
        I1["Packet Arrives"] --> I2["1. Subnet NSG\n(Evaluated First)"] --> I3["2. NIC NSG\n(Evaluated Second)"] --> I4["Reaches VM"]
    end

    subgraph Outbound["Outbound Traffic (VM ➔ External)"]
        direction LR
        O1["VM Sends Packet"] --> O2["1. NIC NSG\n(Evaluated First)"] --> O3["2. Subnet NSG\n(Evaluated Second)"] --> O4["Leaves Subnet"]
    end
```

- **Inbound**: Subnet NSG is checked first $\rightarrow$ NIC NSG is checked second. If Subnet NSG denies it, the packet never reaches the NIC NSG!
- **Outbound**: NIC NSG is checked first $\rightarrow$ Subnet NSG is checked second.

> [!TIP]
> **Industry Best Practice**: Avoid attaching NSGs at both levels unless strictly necessary for defense-in-depth—managing rules at the **Subnet level** alone keeps troubleshooting simple and avoids conflicting rule overrides. That is why `associate_nsg_to_nic` defaults to `false` in `variables.tf`.

---

## 💰 Cost Summary

| Configuration Mode | Estimated Monthly Cost | Notes |
| :--- | :---: | :--- |
| Default (`attach_public_ip = false`) | **\$0.00 / mo** | RG, VNet, Subnet, NSG, and unattached NIC are all free |
| With Public IP (`attach_public_ip = true`) | **~\$3.65 / mo** | Standard Static Public IP bills hourly until destroyed |

---

## 💻 How to Run & Verify

```powershell
cd "day20-create-a-nic"

# 1. Initialize, format & validate
terraform init
terraform fmt -check
terraform validate

# 2. Authenticate, preview & deploy (after az login)
az login
terraform plan "-out=nic.tfplan"
terraform apply "nic.tfplan"

# 3. Inspect NIC private IP & associations
terraform output
az network nic show --resource-group "rg-day20-nic-demo" --name "nic-day20-vm01" --output table

# 4. Clean up
terraform destroy
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Validated NIC, Subnet association, and conditional NIC-NSG/Public IP logic |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 21)
Now that our complete network stack (RG $\rightarrow$ VNet $\rightarrow$ Subnet $\rightarrow$ NSG $\rightarrow$ NIC) is ready:  
👉 **Day 21: Provisioning an Ubuntu Linux Virtual Machine (`azurerm_linux_virtual_machine`) Attached to This NIC!**
