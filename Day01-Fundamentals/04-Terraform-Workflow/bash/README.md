<!-- PMWI-DAY01-STEP-IMAGES:START -->

<!-- Screenshots are placed after the instructions for their mapped lab step. -->



<!-- Screenshot placement is explicitly mapped to the numbered lab instructions. -->

# Lab04 - Terraform Workflow (Bash)

## 1. Open the lab directory

From the repository root:

```bash
# Start from the root of the tf-az-004 repository.
cd Day01-Fundamentals/04-Terraform-Workflow/terraform
pwd
```


![bash: bash terraform working directory](../images/01-bash-terraform-working-directory.png)

## 2. Verify the environment

```bash
terraform version
az account show --output table
az account list --output table
```

Confirm that Terraform is version 1.12.2 and that the correct training subscription is selected.


![bash: bash terraform version](../images/02-bash-terraform-version.png)

![bash: bash version constraints](../images/04-bash-version-constraints.png)

## 3. Prepare your variables

Copy the example file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Open terraform.tfvars in the Cloud Shell editor using `code terraform.tfvars`, if available. Alternatively, use the editor provided in Azure Cloud Shell. Set your own subscription ID, assigned resource group, region, and a globally unique Storage Account name.

Example values (replace these with your own assigned values):

```hcl
subscription_id      = "YOUR-SUBSCRIPTION-ID"
resource_group_name  = "rg-tf004-student01"
location             = "norwayeast"
storage_account_name = "sttf004student01abc"
```

Select your training subscription using the ID in terraform.tfvars:

```bash
SUBSCRIPTION_ID=$(awk -F '"' '/^[[:space:]]*subscription_id[[:space:]]*=/ {print $2}' terraform.tfvars)
az account set --subscription "$SUBSCRIPTION_ID"
az account show --output table
```

Do not commit terraform.tfvars. It contains student-specific configuration.


![bash: bash azurerm provider configuration](../images/05-bash-azurerm-provider-configuration.png)

![bash: bash main terraform configuration](../images/09-bash-main-terraform-configuration.png)

## 4. Initialize Terraform

```bash
terraform init -lockfile=readonly
terraform providers
```

Confirm that AzureRM provider version 4.74.0 is selected and that .terraform.lock.hcl exists.


![bash: bash provider lock file](../images/11-bash-provider-lock-file.png)

![bash: bash terraform init](../images/12-bash-terraform-init.png)

## 5. Format and validate

```bash
terraform fmt
terraform fmt -check
terraform validate
```

Resolve any errors before continuing.


![bash: bash terraform format check](../images/13-bash-terraform-format-check.png)

![bash: bash terraform validation](../images/14-bash-terraform-validation.png)

## 6. Create and review the initial plan

```bash
terraform plan -out=lab04.tfplan
terraform show lab04.tfplan
```

Review the plan. It should propose creating one Storage Account in your assigned resource group. Do not apply a plan that contains unexpected changes.


![bash: bash 04 plan apply](../images/bash-04-plan-apply.png)

## 7. Apply the plan

IMPORTANT: Review the complete plan before applying. Confirm that it contains only the intended changes in your assigned resource group. Never apply an unexpected plan.

```bash
terraform apply lab04.tfplan
```

## 8. Inspect Terraform state and outputs

```bash
terraform state list
terraform state show azurerm_storage_account.lab04
terraform output
```

## 9. Verify the Azure resource

```bash
STORAGE_ACCOUNT_NAME=$(terraform output -raw storage_account_name)
RESOURCE_GROUP=$(grep resource_group_name terraform.tfvars | cut -d "\"" -f 2)
az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP" --output table
```

Confirm the Storage Account is provisioned in norwayeast and uses Standard_LRS.


![bash: bash 05 azure verification](../images/bash-05-azure-verification.png)

## 10. Change replication to GRS

Edit main.tf and change the Storage Account replication setting from LRS to GRS.

Generate and inspect a new plan:

```bash
terraform plan -out=lab04-grs.tfplan
terraform show lab04-grs.tfplan
```

Expect an in-place update. If the plan proposes replacement or deletion, stop and ask the instructor to investigate. Do not apply an unexpected plan.

After reviewing the plan:

```bash
terraform apply lab04-grs.tfplan
az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP" --query "sku.name" --output tsv
```

Confirm the replication setting is Standard_GRS.

## 11. Restore LRS

Edit main.tf and restore the replication setting to LRS.

```bash
terraform plan -out=lab04-restore-lrs.tfplan
terraform show lab04-restore-lrs.tfplan
```

Review the plan and confirm it restores Standard_LRS.

```bash
terraform apply lab04-restore-lrs.tfplan
az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP" --query "sku.name" --output tsv
```

## 12. Destroy the lab resource

Create and inspect a destroy plan:

```bash
terraform plan -destroy -out=lab04-destroy.tfplan
terraform show lab04-destroy.tfplan
```

IMPORTANT: The destroy plan must target only the Storage Account created by this lab. It must not delete the student resource group.

After reviewing and confirming the plan:

```bash
terraform apply lab04-destroy.tfplan
```

## 13. Verify cleanup

```bash
az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP" --output table
terraform state list
```

Azure should report ResourceNotFound for the deleted Storage Account. This is the expected result and confirms that the resource is no longer present. Terraform state list should no longer show azurerm_storage_account.lab04. It may still show data.azurerm_resource_group.student, which references the existing resource group.

The assigned student resource group must remain in Azure.


![bash: bash 06 cleanup](../images/bash-06-cleanup.png)

## Important

- Review every plan before applying it.
- Do not delete the student resource group.
- Do not commit terraform.tfvars, state files, plan files, or the .terraform directory.
- Retain .terraform.lock.hcl as course configuration.

<!-- PMWI-DAY01-STEP-IMAGES:END -->
