<!-- PMWI-DAY01-STEP-IMAGES:START -->

<!-- Screenshots are placed after the instructions for their mapped lab step. -->



<!-- Screenshot placement is explicitly mapped to the numbered lab instructions. -->

# Lab 01 – PowerShell Instructions

These instructions are for Azure Cloud Shell using **PowerShell 7**. Complete the steps in order. Do not run `apply`, `destroy` or `init -upgrade`.

## 1. Change to the Terraform directory

From the repository root:

```powershell
Set-Location "Day01-Fundamentals/01-Terraform-Configuration-and-Providers/terraform"
Get-Location
```

## 2. Verify Terraform

```powershell
terraform version
```

Confirm the CLI version is exactly `1.12.2`. If it is different, stop and contact the instructor.

## 3. Verify Azure CLI authentication and subscription

```powershell
az account show --output table
```

Confirm that the intended training subscription is selected.

AzureRM provider 4.x requires a subscription ID. Set it for this PowerShell session:

```powershell
$env:ARM_SUBSCRIPTION_ID = (az account show --query id --output tsv).Trim()
if ([string]::IsNullOrWhiteSpace($env:ARM_SUBSCRIPTION_ID)) {
    throw "No Azure subscription is selected. Stop and contact the instructor."
}
"ARM_SUBSCRIPTION_ID is set for this PowerShell session."
```

## 4. Inspect the configuration

```powershell
Get-Content "./versions.tf"
Get-Content "./provider.tf"
Get-Content "./main.tf"
```

Confirm:

- Terraform constraint: `= 1.12.2`
- Provider source: `hashicorp/azurerm`
- AzureRM version: `= 4.74.0`
- Data source: `azurerm_client_config.current`


![powershell: configuration files](../images/03-configuration-files.png)

## 5. Initialise using the committed lock file

```powershell
terraform init -input=false -lockfile=readonly
if ($LASTEXITCODE -ne 0) { throw "Terraform init failed. Stop and contact the instructor." }
```

The command must use the existing lock file. If Terraform reports that the lock file needs updating, stop and ask the instructor. Do not use `-upgrade`.


![powershell: terraform init](../images/04-terraform-init.png)

## 6. Check provider selection and lock file

```powershell
terraform providers
Select-String -Path ".terraform.lock.hcl" -Pattern 'registry.terraform.io/hashicorp/azurerm' -Context 0,5
```

Confirm AzureRM version `4.74.0`.


![powershell: provider version](../images/05-provider-version.png)

![powershell: lock file](../images/06-lock-file.png)

## 7. Validate

```powershell
terraform validate
if ($LASTEXITCODE -ne 0) { throw "Terraform validation failed." }
```

Expected: `Success! The configuration is valid.`


![powershell: terraform validate](../images/07-terraform-validate.png)

## 8. Review the plan

```powershell
terraform plan -input=false
if ($LASTEXITCODE -ne 0) { throw "Terraform plan failed." }
```

The data source may be read and output values may appear in the plan. No managed Azure resources should be created, modified or destroyed.

The outputs shown in the plan are not persisted in state because this lab does not run `terraform apply`. Do not use `terraform output` as a check.


![powershell: terraform plan](../images/08-terraform-plan.png)

## Completion checklist

- [ ] Terraform CLI is `1.12.2`.
- [ ] Correct Azure training subscription is selected.
- [ ] `ARM_SUBSCRIPTION_ID` is set in this PowerShell session.
- [ ] `terraform init -lockfile=readonly` succeeds.
- [ ] AzureRM provider version is `4.74.0`.
- [ ] `terraform validate` succeeds.
- [ ] Plan proposes no managed-resource changes.
- [ ] `.terraform.lock.hcl` has not been changed.

## Safety

Do not run `terraform apply`, `terraform destroy` or `terraform init -upgrade`. Keep state local. Do not commit credentials, secrets, `.terraform/` or state files.

<!-- PMWI-DAY01-STEP-IMAGES:END -->
