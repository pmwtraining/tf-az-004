# Lab 04 — Bash Instructions

> ## STOP — PROTECTED COURSE STORAGE ACCOUNT
>
> **DO NOT DELETE OR REPLACE `azurerm_storage_account.lab04`.**
>
> Its physical Azure name is the value returned by `terraform output -raw storage_account_name`. It is in your assigned `rg-tf004-studentNN` resource group and contains the cloned course repository.
>
> Keep these protection locks in place:
> - `PMWI-Protect-ResourceGroup`
> - `PMWI-Protect-StorageAccount`
>
> **Stage 6 is read-only verification. There is no destroy exercise in this lab.**

Use these instructions in **Azure Cloud Shell — Bash**. Run commands in order. Do not skip a checkpoint.

## 0. Enter the lab directory

```bash
cd "$HOME/clouddrive/tf-az-004/Day01-Fundamentals/04-Terraform-Workflow/terraform"
pwd
```

Expected directory ends with `04-Terraform-Workflow/terraform`.

## Stage 1 — Prepare the environment

```bash
terraform version
az account show --query "{user:user.name,subscription:name,tenant:tenantId}" --output table
az account set --subscription "Terraform"
az account show --query "{user:user.name,subscription:name,tenant:tenantId}" --output table
```

Set your own assigned resource group. Replace the example student number:

```bash
STUDENT_ID="student01"
RESOURCE_GROUP="rg-tf004-${STUDENT_ID}"
az group show --name "$RESOURCE_GROUP" --query "{name:name,location:location,id:id}" --output table
```

Check the protection locks:

```bash
az lock list --resource-group "$RESOURCE_GROUP" --output table
```

Do not remove or alter either protection lock. If an expected lock is missing, stop and notify the instructor.

**Checkpoint:** Terraform is `1.12.2`; subscription is `Terraform`; the resource group belongs to you and already exists.

## Stage 2 — Understand the configuration

```bash
ls -la
sed -n '1,200p' versions.tf
sed -n '1,200p' provider.tf
sed -n '1,240p' variables.tf
sed -n '1,260p' main.tf
sed -n '1,200p' outputs.tf
cat terraform.tfvars.example
```

Confirm that the configuration reads the existing resource group and manages **`azurerm_storage_account.lab04`**. Confirm `terraform.tfvars` exists and contains your allocated values; do not overwrite a working file.

```bash
test -f terraform.tfvars && echo "terraform.tfvars present" || echo "STOP: terraform.tfvars missing"
```

**Checkpoint:** you can identify the resource group data source and the protected Storage Account resource.

## Stage 3 — Initialise and validate

```bash
terraform init
terraform providers
terraform fmt -check
terraform validate
```

Expected: AzureRM provider `4.74.0`; formatting and validation succeed. Do not run `terraform init -upgrade`.

**Checkpoint:** all commands complete successfully.

## Stage 4 — Plan and deploy

Create and inspect a saved plan:

```bash
terraform plan -out="lab04-create.tfplan"
terraform show "lab04-create.tfplan"
```

Check carefully:
- the plan creates only `azurerm_storage_account.lab04`;
- it uses your assigned resource group;
- the location is `norwayeast`;
- the initial replication setting is `LRS`;
- it does not create or delete a resource group.

Only after the plan has been reviewed and approved:

```bash
terraform apply "lab04-create.tfplan"
```

Inspect state and outputs:

```bash
terraform state list
terraform state show azurerm_storage_account.lab04
terraform output
```

Record the physical Azure Storage Account name. This is the actual Azure name, not the Terraform address:

```bash
STORAGE_NAME="$(terraform output -raw storage_account_name)"
printf 'Protected Azure Storage Account: %s\n' "$STORAGE_NAME"
```

**Checkpoint:** the Storage Account is deployed in your resource group. Keep this account; it contains the cloned course repository.

## Stage 5 — Change and inspect

Record the current state and output:

```bash
terraform state list
terraform output
```

Open `main.tf` and change only:

```hcl
account_replication_type = "LRS"
```

to:

```hcl
account_replication_type = "GRS"
```

Format, plan and inspect:

```bash
terraform fmt
terraform validate
terraform plan -out="lab04-grs.tfplan"
terraform show "lab04-grs.tfplan"
```

The plan should show an in-place update. If it proposes replacement or deletion of **`azurerm_storage_account.lab04`**, stop and ask the instructor. Do not apply it. If approved:

```bash
terraform apply "lab04-grs.tfplan"
terraform output
```

Verify the Storage Account in Azure:

```bash
az storage account show --name "$STORAGE_NAME" --resource-group "$RESOURCE_GROUP" --query "{name:name,location:primaryLocation,replication:sku.name}" --output table
```

Restore `main.tf` from `GRS` to `LRS`, then:

```bash
terraform fmt
terraform validate
terraform plan -out="lab04-restore-lrs.tfplan"
terraform show "lab04-restore-lrs.tfplan"
```

Confirm an in-place update back to LRS. If approved:

```bash
terraform apply "lab04-restore-lrs.tfplan"
terraform output
az storage account show --name "$STORAGE_NAME" --resource-group "$RESOURCE_GROUP" --query "{name:name,location:primaryLocation,replication:sku.name}" --output table
```

**Checkpoint:** Azure reports LRS and the configuration also specifies LRS. The physical Storage Account name must remain unchanged.

## Stage 6 — Final protection check (READ-ONLY — NO DELETION)

**Do not run a destroy command or create a destroy plan. Do not remove either protection lock.**

Check that Terraform still tracks the protected resource:

```bash
terraform state list
terraform state show azurerm_storage_account.lab04
```

Read the physical Storage Account name from the Terraform output and verify the account still exists:

```bash
STORAGE_NAME="$(terraform output -raw storage_account_name)"
az storage account show --name "$STORAGE_NAME" --resource-group "$RESOURCE_GROUP" --query "{name:name,location:primaryLocation,replication:sku.name,id:id}" --output table
```

Confirm the assigned resource group exists:

```bash
az group show --name "$RESOURCE_GROUP" --query "{name:name,location:location}" --output table
```

List the resource-group locks:

```bash
az lock list --resource-group "$RESOURCE_GROUP" --output table
```

Confirm these named protections are present in the applicable scopes:
- `PMWI-Protect-ResourceGroup`
- `PMWI-Protect-StorageAccount`

Finally, create and inspect a normal plan:

```bash
terraform plan -out="lab04-final-review.tfplan"
terraform show "lab04-final-review.tfplan"
```

If the configuration and Azure resource are in sync, the plan should report no changes. If it proposes to delete or replace **`azurerm_storage_account.lab04`**, stop immediately and contact the instructor.

**Checkpoint:** the account remains present, Terraform state still tracks it, Azure reports LRS, the resource group remains, and the protection locks remain in place.

## Finish

Capture the required evidence listed in `../SCREENSHOTS.md`. Do not commit `.tfstate`, `.tfplan`, credentials or `terraform.tfvars`. The Lab04 Storage Account and cloned course repository must remain intact.
