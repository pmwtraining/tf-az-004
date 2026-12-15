# Lab 04 — PowerShell Instructions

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

Use these instructions in **Azure Cloud Shell — PowerShell**. Run commands in order. Do not skip a checkpoint.

## 0. Enter the lab directory

```powershell
Set-Location "$HOME/clouddrive/tf-az-004/Day01-Fundamentals/04-Terraform-Workflow/terraform"
Get-Location
```

Expected directory ends with `04-Terraform-Workflow/terraform`.

## Stage 1 — Prepare the environment

```powershell
terraform version
az account show --query "{user:user.name,subscription:name,tenant:tenantId}" --output table
az account set --subscription "Terraform"
az account show --query "{user:user.name,subscription:name,tenant:tenantId}" --output table
```

Set your own assigned resource group. Replace the example student number:

```powershell
$StudentId = "student01"
$ResourceGroup = "rg-tf004-$StudentId"
az group show --name $ResourceGroup --query "{name:name,location:location,id:id}" --output table
```

Check the protection locks:

```powershell
az lock list --resource-group $ResourceGroup --output table
```

Do not remove or alter either protection lock. If an expected lock is missing, stop and notify the instructor.

**Checkpoint:** Terraform is `1.12.2`; subscription is `Terraform`; the resource group belongs to you and already exists.

## Stage 2 — Understand the configuration

```powershell
Get-ChildItem -Force
Get-Content .ersions.tf
Get-Content .\provider.tf
Get-Content .ariables.tf
Get-Content .\main.tf
Get-Content .\outputs.tf
Get-Content .	erraform.tfvars.example
```

Confirm that the configuration reads the existing resource group and manages **`azurerm_storage_account.lab04`**. Confirm `terraform.tfvars` exists and contains your allocated values; do not overwrite a working file.

```powershell
if (Test-Path .	erraform.tfvars) {
    Write-Host "terraform.tfvars present" -ForegroundColor Green
}
else {
    throw "STOP: terraform.tfvars is missing. Use the approved student setup procedure."
}
```

**Checkpoint:** you can identify the resource group data source and the protected Storage Account resource.

## Stage 3 — Initialise and validate

```powershell
terraform init
if ($LASTEXITCODE -ne 0) { throw "terraform init failed." }

terraform providers
if ($LASTEXITCODE -ne 0) { throw "terraform providers failed." }

terraform fmt -check
if ($LASTEXITCODE -ne 0) { throw "Formatting check failed." }

terraform validate
if ($LASTEXITCODE -ne 0) { throw "Configuration validation failed." }
```

Expected: AzureRM provider `4.74.0`; formatting and validation succeed. Do not run `terraform init -upgrade`.

**Checkpoint:** all commands complete successfully.

## Stage 4 — Plan and deploy

Create and inspect a saved plan:

```powershell
terraform plan -out="lab04-create.tfplan"
if ($LASTEXITCODE -ne 0) { throw "terraform plan failed." }

terraform show "lab04-create.tfplan"
if ($LASTEXITCODE -ne 0) { throw "Could not display the saved plan." }
```

Check carefully:
- the plan creates only `azurerm_storage_account.lab04`;
- it uses your assigned resource group;
- the location is `norwayeast`;
- the initial replication setting is `LRS`;
- it does not create or delete a resource group.

Only after the plan has been reviewed and approved:

```powershell
terraform apply "lab04-create.tfplan"
if ($LASTEXITCODE -ne 0) { throw "terraform apply failed." }
```

Inspect state and outputs:

```powershell
terraform state list
terraform state show azurerm_storage_account.lab04
terraform output
```

Record the physical Azure Storage Account name. This is the actual Azure name, not the Terraform address:

```powershell
$StorageName = terraform output -raw storage_account_name
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($StorageName)) {
    throw "STOP: could not read the protected Storage Account name from Terraform output."
}
Write-Host "Protected Azure Storage Account: $StorageName" -ForegroundColor Yellow
```

**Checkpoint:** the Storage Account is deployed in your resource group. Keep this account; it contains the cloned course repository.

## Stage 5 — Change and inspect

Record the current state and output:

```powershell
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

```powershell
terraform fmt
if ($LASTEXITCODE -ne 0) { throw "terraform fmt failed." }

terraform validate
if ($LASTEXITCODE -ne 0) { throw "terraform validate failed." }

terraform plan -out="lab04-grs.tfplan"
if ($LASTEXITCODE -ne 0) { throw "GRS plan failed." }

terraform show "lab04-grs.tfplan"
if ($LASTEXITCODE -ne 0) { throw "Could not display GRS plan." }
```

The plan should show an in-place update. If it proposes replacement or deletion of **`azurerm_storage_account.lab04`**, stop and ask the instructor. Do not apply it. If approved:

```powershell
terraform apply "lab04-grs.tfplan"
if ($LASTEXITCODE -ne 0) { throw "GRS apply failed." }

terraform output
```

Verify the Storage Account in Azure:

```powershell
az storage account show --name $StorageName --resource-group $ResourceGroup --query "{name:name,location:primaryLocation,replication:sku.name}" --output table
```

Restore `main.tf` from `GRS` to `LRS`, then:

```powershell
terraform fmt
if ($LASTEXITCODE -ne 0) { throw "terraform fmt failed." }

terraform validate
if ($LASTEXITCODE -ne 0) { throw "terraform validate failed." }

terraform plan -out="lab04-restore-lrs.tfplan"
if ($LASTEXITCODE -ne 0) { throw "LRS restoration plan failed." }

terraform show "lab04-restore-lrs.tfplan"
if ($LASTEXITCODE -ne 0) { throw "Could not display LRS restoration plan." }
```

Confirm an in-place update back to LRS. If approved:

```powershell
terraform apply "lab04-restore-lrs.tfplan"
if ($LASTEXITCODE -ne 0) { throw "LRS restoration apply failed." }

terraform output
az storage account show --name $StorageName --resource-group $ResourceGroup --query "{name:name,location:primaryLocation,replication:sku.name}" --output table
```

**Checkpoint:** Azure reports LRS and the configuration also specifies LRS. The physical Storage Account name must remain unchanged.

## Stage 6 — Final protection check (READ-ONLY — NO DELETION)

**Do not run a destroy command or create a destroy plan. Do not remove either protection lock.**

Check that Terraform still tracks the protected resource:

```powershell
terraform state list
terraform state show azurerm_storage_account.lab04
```

Read the physical Storage Account name from the Terraform output and verify the account still exists:

```powershell
$StorageName = terraform output -raw storage_account_name
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($StorageName)) {
    throw "STOP: could not read the protected Storage Account name from Terraform output."
}

az storage account show --name $StorageName --resource-group $ResourceGroup --query "{name:name,location:primaryLocation,replication:sku.name,id:id}" --output table
if ($LASTEXITCODE -ne 0) {
    throw "STOP: protected Storage Account was not verified in Azure. Contact the instructor."
}
```

Confirm the assigned resource group exists:

```powershell
az group show --name $ResourceGroup --query "{name:name,location:location}" --output table
if ($LASTEXITCODE -ne 0) { throw "Student resource group verification failed." }
```

List the resource-group locks:

```powershell
az lock list --resource-group $ResourceGroup --output table
```

Confirm these named protections are present in the applicable scopes:
- `PMWI-Protect-ResourceGroup`
- `PMWI-Protect-StorageAccount`

Finally, create and inspect a normal plan:

```powershell
terraform plan -out="lab04-final-review.tfplan"
if ($LASTEXITCODE -ne 0) { throw "Final review plan failed." }

terraform show "lab04-final-review.tfplan"
if ($LASTEXITCODE -ne 0) { throw "Could not display final review plan." }
```

If the configuration and Azure resource are in sync, the plan should report no changes. If it proposes to delete or replace **`azurerm_storage_account.lab04`**, stop immediately and contact the instructor.

**Checkpoint:** the account remains present, Terraform state still tracks it, Azure reports LRS, the resource group remains, and the protection locks remain in place.

## Finish

Capture the required evidence listed in `../SCREENSHOTS.md`. Do not commit `.tfstate`, `.tfplan`, credentials or `terraform.tfvars`. The Lab04 Storage Account and cloned course repository must remain intact.
