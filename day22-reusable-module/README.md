# 📅 Day 22: Building Reusable Terraform Modules (`main.tf`, `variables.tf`, `outputs.tf`)

[![Terraform](https://img.shields.io/badge/Terraform-Modules-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform/language/modules)
[![Azure](https://img.shields.io/badge/Azure-Modular_Architecture-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://learn.microsoft.com/en-us/azure/developer/terraform/)
[![Day](https://img.shields.io/badge/Day-22_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 22**, we transition from single-folder scripts to **modular Infrastructure as Code** by building a reusable **Terraform Module** (`modules/azure-network`) containing `main.tf`, `variables.tf`, and `outputs.tf`.

Without modules, deploying separate `dev`, `staging`, and `prod` environments forces teams to copy-paste hundreds of lines of HCL. With a reusable module, you write the infrastructure blueprint **once** and invoke it across any number of environments with different parameters—eliminating duplication and guaranteeing architectural consistency.

---

## 🎯 Day 22 Objectives

- [x] Understand **Root Modules** vs. **Child Modules** in Terraform.
- [x] Create a standardized reusable module inside `modules/azure-network/` (`main.tf`, `variables.tf`, `outputs.tf`).
- [x] Follow HashiCorp's **no `provider` block inside child modules** best practice.
- [x] Consume the same module twice from the root `main.tf` (`module "dev_network"` and `module "prod_network"`).
- [x] Pass values into child modules and retrieve outputs via `module.<name>.<output>`.
- [x] Initialize and validate module wiring with `terraform init`, `terraform fmt -check -recursive`, and `terraform validate`.

---

## 📂 Directory Structure

```plaintext
day22-reusable-module/
│
├── modules/
│   └── azure-network/            # 📦 Reusable Child Module
│       ├── main.tf               # Resource Group, VNet, Subnets, NSG & Associations
│       ├── variables.tf          # Module Input Contract (typed + validated)
│       └── outputs.tf            # Module Output Contract (exposed resource IDs)
│
├── terraform.tf                  # Root Terraform & AzureRM version constraints
├── provider.tf                   # Root AzureRM provider block (inherited by child modules)
├── main.tf                       # Root caller invoking module "dev_network" & "prod_network"
├── outputs.tf                    # Root outputs surfacing child module IDs
└── README.md                     # Documentation
```

---

## 🔄 Module Data Flow (Root $\leftrightarrow$ Child)

```mermaid
flowchart LR
    subgraph Root["Root Module (day22-reusable-module/main.tf)"]
        D["module 'dev_network'\n(10.22.0.0/16 | 2 subnets)"]
        P["module 'prod_network'\n(10.23.0.0/16 | 3 subnets)"]
    end

    subgraph Child["Reusable Child Module (modules/azure-network/)"]
        V["variables.tf\n(Inputs)"] --> M["main.tf\n(RG, VNet, Subnets, NSG)"] --> O["outputs.tf\n(Outputs)"]
    end

    D -->|Calls with Dev inputs| Child
    P -->|Calls with Prod inputs| Child
    O -->|module.dev_network.vnet_id\nmodule.prod_network.vnet_id| RootOut["Root outputs.tf"]
```

---

## 🧠 Key Module Design Rules (DevOps Best Practices)

1. **Standard 3-File Core (`main.tf`, `variables.tf`, `outputs.tf`)**:
   - **`variables.tf`**: Defines the module's **Input API** (types, descriptions, defaults, and validations).
   - **`main.tf`**: Contains `locals` naming logic and resources (`azurerm_resource_group.this`, `azurerm_virtual_network.this`, etc.).
   - **`outputs.tf`**: Defines the module's **Output API** so callers can chain attributes into other modules (like a VM or AKS module).
2. **Never Put `provider "azurerm" {}` Inside a Child Module**:
   - Reusable modules should **inherit** provider configurations from the calling root module. Adding a `provider` block inside a child module breaks `for_each`/`count` on modules and prevents callers from passing aliased providers (`providers = { azurerm = azurerm.dr }`).
3. **Always Run `terraform init` After Creating or Updating Module Calls**:
   - `terraform init` scans `module` blocks, registers local or remote module paths in `.terraform/modules/modules.json`, and downloads any remote modules.
4. **Use the `"this"` Convention for Primary Resources**:
   - Inside single-purpose modules, naming the main resource `"this"` (e.g., `azurerm_virtual_network.this`) keeps internal references clean and self-evident.

---

## 📦 Child Module Contract (`modules/azure-network`)

### 📥 Module Inputs (`modules/azure-network/variables.tf`)

| Name | Description | Type | Default | Required |
| :--- | :--- | :---: | :--- | :---: |
| `environment` | Environment identifier (`dev`, `staging`, `prod`) | `string` | — | **Yes** |
| `project_name` | Short lowercase project identifier for naming | `string` | — | **Yes** |
| `vnet_address_space` | Valid IPv4 CIDR block(s) for the VNet | `list(string)` | — | **Yes** |
| `subnets` | Map of logical subnet names to CIDR prefixes | `map(object(...))` | — | **Yes** |
| `location` | Azure region for all resources | `string` | `"East US"` | No |
| `enable_nsg` | Create an NSG and attach it to all subnets | `bool` | `true` | No |
| `tags` | Additional tags merged with standard module tags | `map(string)` | `{}` | No |

### 📤 Module Outputs (`modules/azure-network/outputs.tf`)

| Name | Description |
| :--- | :--- |
| `resource_group_name` | Name of the provisioned Resource Group |
| `resource_group_id` | ARM ID of the provisioned Resource Group |
| `vnet_id` | ARM ID of the Virtual Network |
| `vnet_name` | Name of the Virtual Network |
| `subnet_ids` | Map of logical subnet keys (`web`, `app`, `data`) to Subnet IDs |
| `nsg_id` | ARM ID of the Network Security Group (`null` if `enable_nsg = false`) |

---

## 💻 How to Run & Verify

```powershell
cd "day22-reusable-module"

# 1. Initialize root + child modules and download providers
terraform init

# 2. Format recursively across root AND modules/
terraform fmt -check -recursive

# 3. Validate root configuration and all child module contracts
terraform validate

# 4. Preview multi-environment plan (after az login)
az login
terraform plan "-out=modules.tfplan"

# 5. Apply or target a single module if needed
terraform apply "modules.tfplan"
terraform destroy
```

### Example: Reusing the Module in `main.tf`
```hcl
module "dev_network" {
  source = "./modules/azure-network"

  project_name       = "azlabs"
  environment        = "dev"
  vnet_address_space = ["10.22.0.0/16"]

  subnets = {
    web = { address_prefixes = ["10.22.1.0/24"] }
    app = { address_prefixes = ["10.22.2.0/24"] }
  }
}
```

---

## 📊 Verification Status

| Check | Status | Notes |
| :--- | :---: | :--- |
| **`terraform init`** | ✅ **Passed** | Registered `dev_network` and `prod_network` modules + `azurerm v3.117.1` |
| **`terraform fmt -check -recursive`** | ✅ **Passed** | Verified formatting across root and `modules/azure-network/` |
| **`terraform validate`** | ✅ **Passed** | Validated both module calls, types, and outputs |
| **`terraform apply`** | ⏳ **Pending Auth** | Requires interactive `az login` (`AADSTS700082` expired refresh token) |

---

## ⏭️ Next Step (Day 23)
Now that we can encapsulate infrastructure in reusable local modules:  
👉 **Day 23: Configuring an Azure Remote Backend (`azurerm`) for Shared State & Locking!**
