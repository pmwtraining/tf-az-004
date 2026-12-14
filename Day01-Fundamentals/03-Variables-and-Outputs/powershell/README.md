<!-- PMWI-DAY01-STEP-IMAGES:START -->

<!-- Screenshots are placed after the instructions for their mapped lab step. -->



<!-- Screenshot placement is explicitly mapped to the numbered lab instructions. -->

# Lab03 – PowerShell Student Instructions
## Terraform Variables and Outputs

### Lab purpose

In this lab, you will work with Terraform input variables, validation rules, data sources and output values.

The exercise reads information from your assigned Azure resource group. It does not create or modify Azure infrastructure.

### 1. Navigate to the Terraform directory

```powershell
Set-Location "$HOME/clouddrive/tf-az-004/Day01-Fundamentals/03-Variables-and-Outputs/terraform"
Get-Location
```


![powershell: powershell terraform working directory](../images/01-powershell-terraform-working-directory.png)

### 2. Verify Terraform and provider versions

```powershell
terraform version
```

Required versions: Terraform CLI 1.12.2 and AzureRM provider 4.74.0.
Do not upgrade either version during this course.


![powershell: powershell terraform version](../images/02-powershell-terraform-version.png)

### 3. Inspect the configuration directory

```powershell
Get-ChildItem -Force
```


![powershell: powershell terraform directory contents](../images/03-powershell-terraform-directory-contents.png)

### 4. Review the Terraform version constraints

```powershell
Get-Content versions.tf
```

Confirm Terraform is pinned to 1.12.2 and AzureRM to 4.74.0.


![powershell: powershell version constraints](../images/04-powershell-version-constraints.png)

### 5. Review the Azure provider configuration

```powershell
Get-Content provider.tf
```


![powershell: powershell azurerm provider configuration](../images/05-powershell-azurerm-provider-configuration.png)

### 6. Review the input variables

```powershell
Get-Content variables.tf
```

Identify the variable types, descriptions, defaults and validation rules.


![powershell: powershell variable definitions](../images/06-powershell-variable-definitions.png)

### 7. Review the example variable file

```powershell
Get-Content terraform.tfvars.example
```


![powershell: powershell example variable values](../images/07-powershell-example-variable-values.png)

### 8. Review your actual variable values

```powershell
Get-Content terraform.tfvars
```

Confirm that the resource group and student number match your allocation.


![powershell: powershell student variable values](../images/08-powershell-student-variable-values.png)

### 9. Review the main configuration and outputs

```powershell
Get-Content main.tf
```

The configuration defines six outputs:
- resource_group_name
- resource_group_location
- location_matches_expected
- environment
- student_number
- subscription_id

The Azure data sources retrieve existing information. They do not create or modify resources.


![powershell: powershell main terraform configuration](../images/09-powershell-main-terraform-configuration.png)

### 10. Inspect the provider lock file

```powershell
Get-Content .terraform.lock.hcl
```

Confirm that AzureRM is locked to version 4.74.0.


![powershell: powershell provider lock file](../images/10-powershell-provider-lock-file.png)

### 11. Initialise Terraform

```powershell
terraform init -lockfile=readonly
```

Expected result: Terraform initialises successfully using the locked provider version.


![powershell: powershell terraform init](../images/11-powershell-terraform-init.png)

### 12. Check Terraform formatting

```powershell
terraform fmt -check -recursive
```

Expected result: no formatting errors.


![powershell: powershell terraform format check](../images/12-powershell-terraform-format-check.png)

### 13. Validate the configuration

```powershell
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```


![powershell: powershell terraform validation](../images/13-powershell-terraform-validation.png)

### 14. Check Terraform state

```powershell
terraform state list
```

At this stage, no valid Terraform state or managed resources should be present.


![powershell: powershell no existing terraform state](../images/14-powershell-no-existing-terraform-state.png)

### 15. Inspect the working directory

```powershell
Get-ChildItem -Force
```

Do not configure remote state in this lab.


![powershell: powershell terraform directory state check](../images/15-powershell-terraform-directory-state-check.png)

### 16. Verify Azure authentication

```powershell
az account show --output table
```

Confirm that you are authenticated to the assigned training subscription.


![powershell: powershell azure subscription verification](../images/16-powershell-azure-subscription-verification.png)

### 17. Verify your assigned resource group

```powershell
az group show --name YOUR_ASSIGNED_RESOURCE_GROUP --query "{Name:name, Location:location, ProvisioningState:properties.provisioningState}" --output table
```

Replace YOUR_ASSIGNED_RESOURCE_GROUP with your allocated resource group name.

Confirm that its location is norwayeast and its provisioning state is Succeeded.


![powershell: powershell student resource group verification](../images/17-powershell-student-resource-group-verification.png)

### 18. Generate a Terraform plan

```powershell
terraform plan
```

Review the six output values. No infrastructure changes should be proposed.


![powershell: powershell terraform plan output](../images/18-powershell-terraform-plan-output.png)

### 19. Override a variable using the command line

```powershell
terraform plan -var="environment=development"
```

Confirm that the environment output changes from training to development.

The command-line value takes precedence over terraform.tfvars.


![powershell: powershell command line variable override](../images/19-powershell-command-line-variable-override.png)

### 20. Set an environment variable

```powershell
$env:TF_VAR_environment = "test"
$env:TF_VAR_environment
terraform plan
```

The environment output should remain training because terraform.tfvars takes precedence over the environment variable.


![powershell: powershell environment variable precedence](../images/20-powershell-environment-variable-precedence.png)

### 21. Override the environment variable using the command line

```powershell
terraform plan -var="environment=development"
```

The output should now show development.


![powershell: powershell command line variable override](../images/21-powershell-command-line-variable-override.png)

### 22. Test environment variable validation

```powershell
terraform plan -var="environment=staging"
```

Expected result: Terraform rejects staging because it is not in the permitted list.


![powershell: powershell invalid environment validation](../images/22-powershell-invalid-environment-validation.png)

### 23. Test resource group name validation

```powershell
terraform plan -var="resource_group_name=invalid-rg"
```

Expected result: Terraform rejects the resource group name because it does not match the required naming pattern.


![powershell: powershell invalid resource group validation](../images/23-powershell-invalid-resource-group-validation.png)

### 24. Test student number validation

```powershell
terraform plan -var="student_number=15"
```

Expected result: Terraform rejects the value because the student number must be between 1 and 12.


![powershell: powershell invalid student number validation](../images/24-powershell-invalid-student-number-validation.png)

### 25. Remove the temporary environment variable

```powershell
if (Test-Path Env:TF_VAR_environment) { Remove-Item Env:TF_VAR_environment }
$env:TF_VAR_environment
```

Expected result: the second command displays no value.

### 26. Confirm the default variable values

```powershell
terraform plan
```

Confirm that the original values are restored:
- environment: training
- resource group: your assigned student resource group
- location: norwayeast
- location_matches_expected: true
- student_number: your assigned student number


![powershell: powershell default variable values](../images/26-powershell-default-variable-values.png)

### 27. Confirm there is no valid Terraform state

```powershell
terraform state list
```

The command should report that no valid state file was found.
A zero-byte state file, if present, is not a valid Terraform state file.


![powershell: powershell empty state file check](../images/27-powershell-empty-state-file-check.png)

### 28. Final verification

```powershell
terraform version
terraform validate
```

Confirm Terraform 1.12.2 and successful configuration validation.


![powershell: powershell final verification](../images/28-powershell-final-verification.png)

## Variable precedence

Terraform evaluates variable values in the following order, from highest to lowest:

1. Command-line -var and -var-file options.
2. *.auto.tfvars and *.auto.tfvars.json files.
3. terraform.tfvars and terraform.tfvars.json.
4. TF_VAR_* environment variables.
5. Variable defaults.

## Important lab restrictions

This is a read-only lab.

Do not execute:

```powershell
terraform apply
terraform destroy
```

Do not delete or modify your assigned Azure resource group.

Terraform state remains local until the dedicated remote state lab.
Do not configure remote state as part of Lab03.

## Completion criteria

You should be able to:

- Explain Terraform input variables.
- Identify variable types, defaults and validation rules.
- Explain variable precedence.
- Override variables using command-line options.
- Demonstrate environment variable precedence.
- Retrieve Azure information using data sources.
- Interpret Terraform output values.
- Validate a Terraform configuration without creating infrastructure.

<!-- PMWI-DAY01-STEP-IMAGES:END -->
