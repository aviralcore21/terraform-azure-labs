# 📅 Day 21: Deploying a Small Test Linux VM (`azurerm_linux_virtual_machine`) & Clean Teardown

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure VM](https://img.shields.io/badge/Azure-Ubuntu_22.04_LTS_(B1s)-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_virtual_machine)
[![Day](https://img.shields.io/badge/Day-21_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 21**, we assemble every Azure networking layer learned so far (**Resource Group**, **VNet**, **Subnet**, **NSG**, **Public IP**, **NIC**) to deploy a small, low-cost **Ubuntu 22.04 LTS Linux Virtual Machine (`Standard_B1s`)** using `azurerm_linux_virtual_machine`, verify SSH readiness, and perform a **verified clean teardown** so zero billable disks or IPs remain.

---

## 🎯 Day 21 Objectives

- [x] Verify all **prerequisites** before provisioning Azure compute resources.
- [x] Provision a full VM stack (`RG` $\rightarrow$ `VNet` $\rightarrow$ `Subnet` $\rightarrow$ `NSG` $\rightarrow$ `Public IP` $\rightarrow$ `NIC` $\rightarrow$ `Linux VM`).
- [x] Enforce **SSH key authentication** (`disable_password_authentication = true`) and restricted admin CIDR rules.
- [x] Configure `delete_os_disk_on_deletion = true` in `provider.tf` to prevent orphaned disks on teardown.
- [ ] Authenticate (`az login`), deploy live via `terraform apply`, test SSH, and clean up via `terraform destroy`.

---

## ✅ Prerequisites Checklist

Before deploying an Azure Virtual Machine with Terraform, confirm all 5 prerequisites:

| Prerequisite | How to Check / Prepare | Why It Is Required |
| :--- | :--- | :--- |
| **1. Terraform CLI (`>= 1.5.0`)** | `terraform -version` | Executes HCL and downloads `azurerm` + `tls` providers |
| **2. Azure CLI & Active Session** | `az login` & `az account show` | Authenticates Terraform to your Azure subscription with `Contributor` RBAC |
| **3. Resource Providers Registered** | `az provider register -n Microsoft.Compute` <br/> `az provider register -n Microsoft.Network` | New Azure subscriptions must register Compute & Network namespaces once |
| **4. SSH Key Pair** | Generate locally: `ssh-keygen -t ed25519` | Passwordless SSH is disabled (`disable_password_authentication = true`); pass `~/.ssh/id_ed25519.pub` via `-var="ssh_public_key=..."` *(lab defaults to an ephemeral `tls_private_key`)* |
| **5. Your Current Public IP** | `(Invoke-RestMethod https://ifconfig.me/ip).Trim()` | Passed to `allowed_admin_cidr` (e.g. `"203.0.113.10/32"`). Wildcard `*` or `0.0.0.0/0` is blocked by validation! |

> [!WARNING]
> **Security Note on `tls_private_key`**: Generating an SSH key inside Terraform (`tls_private_key`) is convenient for quick labs, **but stores the private key inside `terraform.tfstate`**. For production VMs, always generate keys locally and pass only the `.pub` public key!

---

## 🏗️ Complete VM Stack Architecture

```mermaid
flowchart TD
    RG["Resource Group\nrg-day21-linuxvm-test"] --> VNET["VNet: vnet-day21-vm\n(10.21.0.0/16)"]
    RG --> NSG["NSG: nsg-day21-vm\n(Allow SSH 22 from Admin IP Only)"]
    RG --> PIP["Public IP: pip-day21-vm\n(Standard | Static)"]
    VNET --> SUB["Subnet: snet-day21-vm\n(10.21.1.0/24)"]
    NSG -.->|Associated| SUB
    SUB --> NIC["NIC: nic-day21-vm"]
    PIP --> NIC
    NIC --> VM["Ubuntu 22.04 LTS VM\nvm-day21-ubuntu-test (Standard_B1s)"]
    DISK["OS Managed Disk\nosdisk-vm-day21-ubuntu-test (Standard_LRS)"] --> VM
```

---

## 💰 Cost Breakdown & Right-Sizing

We deliberately selected **`Standard_B1s`** (1 vCPU, 1 GiB RAM) + **`Standard_LRS`** HDD OS disk to keep testing costs minimal:

| Component | SKU / Tier | Approximate Cost |
| :--- | :--- | :---: |
| Linux Virtual Machine | `Standard_B1s` (Ubuntu 22.04 LTS Gen2) | ~\$0.0104 / hr (~\$7.59 / mo)* |
| OS Managed Disk | `Standard_LRS` (30 GiB) | ~\$1.54 / mo |
| Public IP Address | `Standard` (`Static`) | ~\$0.005 / hr (~\$3.65 / mo) |
| RG / VNet / Subnet / NSG / NIC | Standard | **\$0.00** |

*\*Eligible for 750 free hours/month on Azure Free Tier accounts during the first 12 months.*

> [!CAUTION]
> **Deallocating/Shutting down a VM inside Linux does NOT stop Managed Disk or Public IP charges!** Always run `terraform destroy` as soon as you finish your lab.

---

## 💻 Deployment & Verification Steps

### 1. Initialize, Format & Validate
```powershell
cd "day21-deploy-small-test-linux-vm"
terraform init
terraform fmt -check
terraform validate
```

### 2. Authenticate & Deploy with Your Own Public IP & SSH Key
```powershell
az login

# Fetch your current public IP for SSH allowlisting
$MY_IP = (Invoke-RestMethod -Uri "https://ifconfig.me/ip").Trim()

# Preview and apply
terraform plan -var="allowed_admin_cidr=$MY_IP/32" "-out=vm.tfplan"
terraform apply "vm.tfplan"
```

### 3. Connect via SSH
If you used the auto-generated ephemeral key:
```powershell
terraform output -raw generated_private_key_pem | Out-File -Encoding ascii -FilePath .\day21_key.pem
ssh -i .\day21_key.pem azureuser@$(terraform output -raw vm_public_ip)
```
*(Remember to delete `day21_key.pem` after cleanup and never commit private keys!)*

---

## 🧹 Safe Resource Cleanup & Verification

Notice in [`provider.tf`](provider.tf) we enabled:
```hcl
provider "azurerm" {
  features {
    virtual_machine {
      delete_os_disk_on_deletion = true
    }
  }
}
```
This guarantees Terraform deletes the **OS Managed Disk** automatically alongside the VM instead of leaving an orphaned billing disk behind.

### Run Teardown:
```powershell
terraform destroy -var="allowed_admin_cidr=$MY_IP/32"
```

### Verify 100% Cleanup (Terraform + Azure CLI):
```powershell
# 1. Confirm Terraform state is empty
terraform state list

# 2. Confirm Resource Group no longer exists in Azure (expected: false)
az group exists --name "rg-day21-linuxvm-test"

# 3. Audit subscription for any orphaned disks or Public IPs
az disk list --query "[?managedBy==null].[name,resourceGroup,diskSizeGb]" --output table
az network public-ip list --query "[?ipConfiguration==null].[name,resourceGroup,ipAddress]" --output table
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Installed `hashicorp/azurerm v3.117.1` and `hashicorp/tls v4.x` |
| **`terraform fmt -check`** | ✅ **Passed** | Canonical HCL formatting verified |
| **`terraform validate`** | ✅ **Passed** | Validated full VM stack, SSH configuration, and CIDR guardrails |
| **`terraform apply` / `destroy`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 22)
Now that we can provision and tear down compute + networking stacks cleanly:  
👉 **Day 22: Refactoring Infrastructure into Reusable Terraform Modules!**
