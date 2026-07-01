# Deployment of Virtual Machine and Storing Passwords in Key Vault Securely

This Terraform project provisions one or more Azure Virtual Machines (Windows or Linux) along with all supporting infrastructure. Each VM's auto-generated admin password is stored securely in a dedicated Azure Key Vault using RBAC authorization — no passwords are ever hard-coded or stored in Terraform state in plain text.

---

## Architecture Overview

Each VM entry in `terraform.tfvars` deploys the following resources in isolation:

| Resource | Description |
|---|---|
| Resource Group | Scoped per VM (`rg-<name>`) |
| Virtual Network | Dedicated VNet per VM |
| Subnet | Single subnet inside the VNet |
| Network Interface | NIC attached to the subnet |
| Key Vault | Dedicated vault per VM (`kv-<name>-<random>`) |
| Key Vault Secret | VM admin password stored as a secret |
| Linux / Windows VM | Provisioned based on `os_type` |

---

## Prerequisites

Before deploying, ensure the following tools are installed:

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.3
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) >= 2.50
- An active Azure subscription with permission to create resources and assign RBAC roles (e.g. **Owner** or **Contributor + User Access Administrator**)

---

## Step 1 — Clone the Repository

```bash
git clone <your-repository-url>
cd vm-module
```

---

## Step 2 — Authenticate with Azure CLI

Terraform uses your Azure CLI session for authentication via the `azurerm` provider.

```bash
az login
```

If you have multiple subscriptions, set the one you want to deploy into:

```bash
az account set --subscription "<your-subscription-id>"
```

Verify the correct subscription is active:

```bash
az account show --output table
```

---

## Step 3 — Verify and Assign Required RBAC Roles

The identity running `terraform apply` must hold the following roles at the **subscription scope** (or at minimum the target resource group scope):

| Role | Scope | Purpose |
|---|---|---|
| **Contributor** | Subscription / Resource Group | Create and manage all Azure resources (VMs, VNets, NICs, Key Vaults, etc.) |
| **User Access Administrator** | Subscription / Resource Group | Assign the Key Vault Secrets Officer role to itself during deployment |

> **Tip:** The built-in **Owner** role covers both of the above and is the simplest option for a dev/test environment. In production, use the two separate roles scoped as narrowly as possible.

To verify your current role assignments:

```bash
az role assignment list --assignee $(az ad signed-in-user show --query id -o tsv) --output table
```

To assign the required roles (replace `<subscription-id>`):

```bash
# Contributor
az role assignment create \
  --assignee $(az ad signed-in-user show --query id -o tsv) \
  --role "Contributor" \
  --scope "/subscriptions/<subscription-id>"

# User Access Administrator
az role assignment create \
  --assignee $(az ad signed-in-user show --query id -o tsv) \
  --role "User Access Administrator" \
  --scope "/subscriptions/<subscription-id>"
```

### Role assigned automatically by Terraform (on each Key Vault)

During deployment, Terraform assigns the following role to the deploying principal on each Key Vault it creates:

| Role | Scope | Purpose |
|---|---|---|
| **Key Vault Secrets Officer** | Key Vault (resource level) | Allows Terraform to create, read, update, and delete secrets inside the vault |

This assignment is defined in `modules/keyvault/main.tf` via `azurerm_role_assignment.kv_secret_officer`. A 30-second wait (`time_sleep`) is applied after the Key Vault is created to allow the role assignment to propagate through Azure AD before any secrets are written.

---

## Step 4 — Review and Modify VM Configuration

All VM definitions live in `terraform.tfvars`. Open the file and adjust the values to match your requirements.

```hcl
# terraform.tfvars

vms = {
  vm1 = {
    name                    = "vm-1"
    location                = "eastus"          # Azure region
    size                    = "Standard_DS1_v2" # VM SKU
    os_type                 = "windows"         # "windows" or "linux"
    vnet_address_space      = ["10.0.0.0/16"]
    subnet_address_prefixes = ["10.0.1.0/24"]
  }
  vm2 = {
    name                    = "vm-2"
    location                = "westus"
    size                    = "Standard_DS1_v2"
    os_type                 = "linux"
    vnet_address_space      = ["10.1.0.0/16"]
    subnet_address_prefixes = ["10.1.1.0/24"]
  }
}
```

### Common modifications

**Change the VM size**

Replace the `size` value with any valid Azure VM SKU:

```hcl
size = "Standard_D2s_v3"
```

**Change the region**

```hcl
location = "uksouth"
```

**Add a new VM**

Copy an existing block and give it a unique key and name:

```hcl
vm4 = {
  name                    = "vm-4"
  location                = "northeurope"
  size                    = "Standard_B2s"
  os_type                 = "linux"
  vnet_address_space      = ["10.3.0.0/16"]
  subnet_address_prefixes = ["10.3.1.0/24"]
}
```

**Remove a VM**

Delete the corresponding block from `terraform.tfvars` and run `terraform apply`. Terraform will destroy only the removed VM's resources.

**Change the OS disk type** (optional — edit `modules/vm/variables.tf` defaults)

```hcl
os_disk = {
  caching              = "ReadWrite"
  storage_account_type = "Premium_LRS"  # upgrade from Standard_LRS
}
```

**Change the admin username** (optional — edit `modules/vm/variables.tf` defaults)

```hcl
admin_username = "myadmin"
```

> **Note:** The admin password is always auto-generated by Terraform and stored in Key Vault. You do not set it manually.

---

## Step 5 — Initialize Terraform

Download the required providers (`azurerm`, `random`, `time`):

```bash
terraform init
```

---

## Step 6 — Preview the Deployment Plan

Review what Terraform will create before applying:

```bash
terraform plan
```

Check the plan output carefully, especially:
- The number of resources being created
- The Key Vault names (they include a random suffix for global uniqueness)
- The VM sizes and locations

---

## Step 7 — Deploy the Infrastructure

```bash
terraform apply
```

Type `yes` when prompted to confirm. The deployment typically takes **3–5 minutes** per VM.

Terraform will output a summary of all deployed VMs when complete:

```
Outputs:

vm_details = {
  "vm1" = {
    key_vault_name      = "kv-vm-1-ab12c"
    nic_id              = "/subscriptions/.../networkInterfaces/vm-1-nic"
    private_ip_address  = "10.0.1.4"
    resource_group_name = "rg-vm-1"
    vm_id               = "/subscriptions/.../virtualMachines/vm-1"
    vm_location         = "eastus"
    vm_name             = "vm-1"
  }
  ...
}
```

---

## Step 8 — Retrieve the VM Password from Key Vault

Passwords are never printed in Terraform output. Retrieve them from Key Vault after deployment.

**Using Azure CLI:**

```bash
az keyvault secret show \
  --vault-name "<key_vault_name from output>" \
  --name "<vm-name>-admin-password" \
  --query value \
  --output tsv
```

Example:

```bash
az keyvault secret show \
  --vault-name "kv-vm-1-ab12c" \
  --name "vm-1-admin-password" \
  --query value \
  --output tsv
```

**Using the Azure Portal:**

1. Navigate to **Key Vaults** in the Azure Portal.
2. Open the vault (e.g. `kv-vm-1-ab12c`).
3. Go to **Objects → Secrets**.
4. Click on `vm-1-admin-password` → select the current version → click **Show Secret Value**.

### Granting password read access to other identities

To allow other users or service principals (e.g. operators, CI/CD pipelines) to read VM passwords from Key Vault, assign the **Key Vault Secrets User** role on the relevant vault:

| Role | Scope | Purpose |
|---|---|---|
| **Key Vault Secrets User** | Key Vault (resource level) | Read-only access to secret values |

```bash
az role assignment create \
  --assignee "<object-id-of-reader>" \
  --role "Key Vault Secrets User" \
  --scope "/subscriptions/<subscription-id>/resourceGroups/rg-<vm-name>/providers/Microsoft.KeyVault/vaults/<key-vault-name>"
```

---

## Step 9 — Destroy the Infrastructure

To remove all resources created by this project:

```bash
terraform destroy
```

Type `yes` when prompted. This will delete all VMs, Key Vaults, VNets, NICs, and Resource Groups created by this configuration.

---

## Security Notes

- Passwords are generated with `random_password` (16 characters, includes special characters) and are **never hard-coded**.
- Key Vaults use **RBAC authorization** (`enable_rbac_authorization = true`). The deploying principal is automatically assigned the **Key Vault Secrets Officer** role.
- A `time_sleep` of 30 seconds is applied after Key Vault creation to allow the RBAC role assignment to propagate before secrets are written.
- The Terraform state file (`terraform.tfstate`) contains sensitive data. Store it in a remote backend (e.g. Azure Blob Storage) with encryption and access controls in production environments.

---

## Project Structure

```
vm-module/
├── main.tf              # Root module — iterates over var.vms and calls the vm module
├── outputs.tf           # Exposes vm_details output map
├── providers.tf         # azurerm, random, and time provider configuration
├── variables.tf         # Input variable definitions
├── terraform.tfvars     # VM configuration values
└── modules/
    ├── vm/              # Core VM module (NIC, VM, password, Key Vault secret)
    ├── keyvault/        # Key Vault + RBAC role assignment
    ├── vnet/            # VNet + Subnet
    └── resourcegroup/   # Resource Group
```
