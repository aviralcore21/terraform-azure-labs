# 📅 Day 08: Running `terraform init` & Provider/Plugin Initialization

[![Terraform](https://img.shields.io/badge/Terraform-1.14.7-844FBA?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AzureRM](https://img.shields.io/badge/AzureRM-v3.117.1-0089D6?style=for-the-badge&logo=microsoft-azure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/3.117.1)
[![Day](https://img.shields.io/badge/Day-08_of_30-orange?style=for-the-badge)](https://github.com/)

---

## 📌 Overview

On **Day 08**, we focus on **`terraform init`**—the mandatory first command you run in any new or cloned Terraform working directory.

Before Terraform can validate syntax, compute a plan, or provision infrastructure in Microsoft Azure, it needs to prepare the local workspace. Running `terraform init` initializes the **state backend**, downloads required **provider plugins** (such as `hashicorp/azurerm`), installs any referenced **modules**, and creates a **dependency lock file** (`.terraform.lock.hcl`) to guarantee reproducible runs across teams and CI/CD pipelines.

---

## 🎯 Day 08 Objectives

- [x] Execute `terraform init` in a fresh Terraform configuration directory.
- [x] Understand the 4 internal phases of `terraform init`.
- [x] Inspect the generated `.terraform/` directory and downloaded provider binary.
- [x] Understand the `.terraform.lock.hcl` dependency lock file and cryptographic hashes (`h1:` & `zh:`).
- [x] Know what should be committed to Git (`.terraform.lock.hcl`) vs. ignored (`.terraform/`).
- [x] Verify initialized providers using `terraform providers` and `terraform validate`.

---

## ⚙️ How `terraform init` Works (Under the Hood)

When you run `terraform init`, Terraform performs up to four operations in sequence:

```mermaid
sequenceDiagram
    autonumber
    actor DevOps as Engineer
    participant CLI as Terraform CLI
    participant Reg as Terraform Registry<br/>(registry.terraform.io)
    participant Local as Local Workspace<br/>(.terraform/ & .terraform.lock.hcl)

    DevOps->>CLI: terraform init
    Note over CLI,Local: Phase 1: Backend Initialization
    CLI->>Local: Configure local or remote state backend

    Note over CLI,Reg: Phase 2: Module Installation (if any)
    CLI->>Local: Download child modules into .terraform/modules/

    Note over CLI,Reg: Phase 3: Provider Plugin Resolution
    CLI->>Reg: Query /.well-known/terraform.json & versions (~> 3.0)
    Reg-->>CLI: Resolve latest matching version (v3.117.1)
    CLI->>Reg: Download provider binary + SHA256SUMS + GPG signature
    Reg-->>CLI: Verify HashiCorp signature & extract executable
    CLI->>Local: Save plugin to .terraform/providers/.../windows_amd64/

    Note over CLI,Local: Phase 4: Lock File Generation
    CLI->>Local: Write version, constraints & hashes to .terraform.lock.hcl
    CLI-->>DevOps: Terraform has been successfully initialized!
```

### Summary of the 4 Phases:
1. **Backend Initialization**: Configures where Terraform stores state (`terraform.tfstate`). By default, if no `backend` block is specified, it initializes the **local** backend.
2. **Module Installation**: Downloads any external or registry child modules into `.terraform/modules/`.
3. **Provider Plugin Initialization**: Reads `required_providers` from `terraform.tf`, queries the Terraform Registry for versions matching your constraints (`~> 3.0`), verifies the cryptographic GPG signature from HashiCorp, and downloads the OS-specific binary.
4. **Lock File Creation**: Records the exact provider version and checksums in `.terraform.lock.hcl` so future `terraform init` runs use the exact same provider binary.

---

## 🧪 Hands-On Execution & Actual Output

### 1. Configuration Files Used (`day8-plugin-instal/`)
- **`terraform.tf`**: Declares `required_version = ">= 1.5.0"` and `hashicorp/azurerm` with constraint `"~> 3.0"`.
- **`provider.tf`**: Configures `provider "azurerm" { features {} }`.
- **`main.tf`**: Declares an `azurerm_resource_group` (`rg-day08-init-demo`) to verify validation against the provider schema.

### 2. Running `terraform init`
```powershell
terraform init
```

**Actual Command Output:**
```plaintext
Initializing the backend...
Initializing provider plugins...
- Finding hashicorp/azurerm versions matching "~> 3.0"...
- Installing hashicorp/azurerm v3.117.1...
- Installed hashicorp/azurerm v3.117.1 (signed by HashiCorp)
Terraform has created a lock file .terraform.lock.hcl to record the provider
selections it made above. Include this file in your version control repository
so that Terraform can guarantee to make the same selections by default when
you run "terraform init" in the future.

Terraform has been successfully initialized!

You may now begin working with Terraform. Try running "terraform plan" to see
any changes that are required for your infrastructure. All Terraform commands
should now work.

If you ever set or change modules or backend configuration for Terraform,
rerun this command to reinitialize your working directory. If you forget, other
commands will detect it and remind you to do so if necessary.
```

### 3. Verifying Initialization
After initialization, run `terraform providers` and `terraform validate`:

```powershell
terraform providers
```
**Output:**
```plaintext
Providers required by configuration:
.
└── provider[registry.terraform.io/hashicorp/azurerm] ~> 3.0
```

```powershell
terraform validate
```
**Output:**
```plaintext
Success! The configuration is valid.
```

---

## 📂 Inspecting Generated Artifacts

After running `terraform init`, two new items appear in your working directory:

```plaintext
day8-plugin-instal/
│
├── .terraform/                                       # ❌ DO NOT commit to Git (ignored via .gitignore)
│   └── providers/
│       └── registry.terraform.io/
│           └── hashicorp/
│               └── azurerm/
│                   └── 3.117.1/
│                       └── windows_amd64/
│                           ├── LICENSE.txt
│                           └── terraform-provider-azurerm_v3.117.1_x5.exe  (~228 MB)
│
├── .terraform.lock.hcl                               # ✅ COMMIT to Git (Dependency Lock File)
├── main.tf
├── provider.tf
├── terraform.tf
└── README.md
```

### 1. The `.terraform/` Directory
- Acts as a local plugin and module cache for this working directory.
- Notice the binary size: `terraform-provider-azurerm_v3.117.1_x5.exe` is **238,687,232 bytes (~228 MB)**.
- Because provider binaries are large and OS-specific, `.terraform/` should **always** be excluded in `.gitignore`.

### 2. The `.terraform.lock.hcl` File
Let's inspect the generated lock file:

```hcl
# This file is maintained automatically by "terraform init".
# Manual edits may be lost in future updates.

provider "registry.terraform.io/hashicorp/azurerm" {
  version     = "3.117.1"
  constraints = "~> 3.0"
  hashes = [
    "h1:Y9J+emydHX7LpJYKdF9Zmng0zcRR86Awm/t28LNzb68=",
    "zh:0c513676836e3c50d004ece7d2624a8aff6faac14b833b96feeac2e4bc2c1c12",
    # ... additional platform checksums
  ]
}
```

- **`version`**: Exact version selected (`3.117.1`), even though `terraform.tf` only specified `~> 3.0`.
- **`constraints`**: Records the constraint that led to this selection.
- **`hashes`**:
  - `h1:` — Hash computed over the unzipped provider package contents for the local platform (`windows_amd64`).
  - `zh:` — Official SHA-256 hashes of the `.zip` archives published in the registry for multiple architectures (Windows, Linux, macOS).

### Git Tracking Rules: `.terraform/` vs `.terraform.lock.hcl`

| Artifact | Track in Git? | Reason |
| :--- | :---: | :--- |
| **`.terraform/`** | ❌ **No** | Huge binary files (~200+ MB), OS-specific, automatically recreated by `terraform init`. |
| **`.terraform.lock.hcl`** | ✅ **Yes** | Lightweight text file that guarantees everyone (and CI/CD) runs the exact same, verified provider version. |

---

## 🛠️ Essential `terraform init` Flags

| Command / Flag | Purpose | When to Use |
| :--- | :--- | :--- |
| `terraform init` | Standard initialization | First time setup or after adding a new provider/module |
| `terraform init -upgrade` | Upgrades providers & modules to newest allowed version | When you want `3.x` to pull a newer patch/minor release and update `.terraform.lock.hcl` |
| `terraform init -reconfigure` | Re-initializes backend, ignoring any existing state | When switching to a clean backend configuration |
| `terraform init -migrate-state` | Re-initializes backend and copies existing state | When moving local state to a remote Azure Storage backend |
| `terraform init -backend=false` | Initializes plugins/modules without configuring backend | Useful in CI pipelines just running `terraform validate` |
| `terraform providers lock` | Pre-populates lock hashes for other OS platforms | When developing on Windows (`windows_amd64`) and deploying via Linux CI (`linux_amd64`) |

---

## 🚨 Troubleshooting Common Initialization Issues

| Error / Symptom | Cause | Resolution |
| :--- | :--- | :--- |
| `Failed to query available provider packages` | No internet access, DNS issue, or corporate proxy blocking `registry.terraform.io` | Verify internet/VPN/proxy settings (`HTTPS_PROXY`) or configure a local filesystem mirror |
| `Locked provider does not match configured version` | You edited `version` in `terraform.tf`, but `.terraform.lock.hcl` still pins the old version | Run `terraform init -upgrade` to resolve the new constraint and update the lock file |
| `Error: Inconsistent dependency lock file` (in Linux CI) | Lock file created on Windows only had `h1:` hash for Windows, or missing platform checksums | Run `terraform providers lock -platform=windows_amd64 -platform=linux_amd64` and commit `.terraform.lock.hcl` |
| `Plugin reinitialization required` | A new provider or module was added to `.tf` files after the initial setup | Simply re-run `terraform init` |

---

## 📋 Commands Reference (Day 08)

| Command | Description |
| :--- | :--- |
| `terraform init` | Downloads providers/modules, initializes backend, creates `.terraform.lock.hcl` |
| `terraform init -upgrade` | Updates provider plugins to latest matching constraint and updates lock file |
| `terraform providers` | Displays a tree of providers required by the current configuration |
| `terraform validate` | Validates HCL syntax and arguments against downloaded provider schemas |
| `terraform fmt` | Formats `.tf` files to canonical HashiCorp styling |

---

## ⏭️ Next Step (Day 09)
Now that our workspace is initialized and provider plugins are verified:  
👉 **Day 09: Deep Dive into `terraform plan` & `terraform apply` — Creating Live Infrastructure on Azure!**
