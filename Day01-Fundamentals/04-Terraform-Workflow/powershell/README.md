<!-- PMWI-DAY01-STEP-IMAGES:START -->

<!-- Screenshots are placed after the instructions for their mapped lab step. -->



<!-- Screenshot placement is explicitly mapped to the numbered lab instructions. -->

# Lab04 - Terraform Workflow (PowerShell)

## 1. Open the lab directory

From the repository root:

```powershell
Set-Location "Day01-Fundamentals/04-Terraform-Workflow/terraform"
Get-Location
```


![powershell: powershell terraform working directory](../images/01-powershell-terraform-working-directory.png)

## 2. Verify the environment

```powershell
terraform version
az account show --output table
az account list --output table
```

Confirm that the Terraform CLI version is exactly 1.12.2. Stop and contact the instructor if another version is installed. Confirm that the correct training subscription is selected.


![powershell: powershell terraform version](../images/02-powershell-terraform-version.png)

![powershell: powershell version constraints](../images/04-powershell-version-constraints.png)

## 3. Prepare your variables

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit terraform.tfvars using code terraform.tfvars if available; otherwise use the editor provided in Azure Cloud Shell. Set your own subscription ID, assigned resource group, region, and a globally unique Storage Account name.

Example values (replace these with your own assigned values):

```hcl
subscription_id      = "YOUR-SUBSCRIPTION-ID"
resource_group_name  = "rg-tf004-student01"
location             = "norwayeast"
storage_account_name = "sttf004student01abc"
```

Select your training subscription using the ID in terraform.tfvars:

```powershell
$subscriptionId = (Get-Content terraform.tfvars | Where-Object { $_ -match '^\s*subscription_id\s*=' }) -replace '^.*=\s*"?([^"]+)"?\s*$', '$1'
az account set --subscription $subscriptionId
az account show --output table
```

Do not commit terraform.tfvars. It contains student-specific configuration.


![powershell: powershell azurerm provider configuration](../images/05-powershell-azurerm-provider-configuration.png)

## 4. Initialize Terraform

```powershell
terraform init -lockfile=readonly
terraform providers
```

Confirm that AzureRM provider version 4.74.0 is selected and that .terraform.lock.hcl exists.


![powershell: powershell provider lock file](../images/10-powershell-provider-lock-file.png)

![powershell: powershell terraform init](../images/11-powershell-terraform-init.png)

## 5. Format and validate

```powershell
terraform fmt
terraform fmt -check
terraform validate
```

Resolve any errors before continuing.


![powershell: powershell terraform format check](../images/12-powershell-terraform-format-check.png)

![powershell: powershell terraform validation](../images/13-powershell-terraform-validation.png)

## 6. Create and review the initial plan

```powershell
terraform plan -out="lab04.tfplan"
terraform show "lab04.tfplan"
```

IMPORTANT: Review the complete plan before applying. It should propose creating exactly one Storage Account in your assigned resource group. Confirm that no other resources will be created, changed, or destroyed. Never apply an unexpected plan.


![powershell: powershell 04 plan apply](../images/powershell-04-plan-apply.png)

## 7. Apply the plan

After reviewing the plan and confirming that it is correct:

```powershell
terraform apply "lab04.tfplan"
```

## 8. Inspect Terraform state and outputs

```powershell
terraform state list
terraform state show azurerm_storage_account.lab04
terraform output
```

## 9. Verify the Azure resource

```powershell
$storageAccountName = terraform output -raw storage_account_name
$resourceGroup = (Select-String -Path terraform.tfvars -Pattern "^resource_group_name").Line.Split("=")[1].Trim().Trim('"')
az storage account show --name $storageAccountName --resource-group $resourceGroup --output table
```

Confirm the Storage Account is provisioned in norwayeast and uses Standard_LRS.


![powershell: powershell 05 azure verification](../images/powershell-05-azure-verification.png)

## 10. Change replication to GRS

Edit main.tf and change the Storage Account replication setting from LRS to GRS.

Generate and inspect a new plan:

```powershell
terraform plan -out="lab04-grs.tfplan"
terraform show "lab04-grs.tfplan"
```

Expect an in-place update. If the plan proposes replacement or deletion, stop and ask the instructor to investigate. Do not apply an unexpected plan.

After reviewing the plan:

```powershell
terraform apply "lab04-grs.tfplan"
az storage account show --name $storageAccountName --resource-group $resourceGroup --query "sku.name" --output tsv
```

Confirm the replication setting is Standard_GRS.

## 11. Restore LRS

Edit main.tf and restore the replication setting to LRS.

```powershell
terraform plan -out="lab04-restore-lrs.tfplan"
terraform show "lab04-restore-lrs.tfplan"
```

Review the plan and confirm it restores Standard_LRS.

```powershell
terraform apply "lab04-restore-lrs.tfplan"
az storage account show --name $storageAccountName --resource-group $resourceGroup --query "sku.name" --output tsv
```

## 12. Destroy the lab resource

Create and inspect a destroy plan:

```powershell
terraform plan -destroy -out="lab04-destroy.tfplan"
terraform show "lab04-destroy.tfplan"
```

IMPORTANT: The destroy plan must target only the Storage Account created by this lab. It must not delete the student resource group.

After reviewing and confirming the plan:

```powershell
terraform apply "lab04-destroy.tfplan"
```

## 13. Verify cleanup

```powershell
az storage account show --name $storageAccountName --resource-group $resourceGroup --output table
terraform state list
```

Azure should report ResourceNotFound for the deleted Storage Account. Terraform state list should no longer show azurerm_storage_account.lab04. It may still show data.azurerm_resource_group.student, which references the existing resource group.

The assigned student resource group must remain in Azure.


![powershell: powershell 06 cleanup](../images/powershell-06-cleanup.png)

## Important

- Review every plan before applying it.
- Do not delete the student resource group.
- Do not commit terraform.tfvars, state files, plan files, or the .terraform directory.
- Retain .terraform.lock.hcl as course configuration.

<!-- PMWI-DAY01-STEP-IMAGES:END -->
