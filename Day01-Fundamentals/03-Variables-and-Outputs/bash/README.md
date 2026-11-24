# Lab03 – Bash Student Instructions
## Terraform Variables and Outputs

### Lab purpose

In this lab, you will work with Terraform input variables, validation rules, data sources and output values.

The exercise reads information from your assigned Azure resource group. It does not create or modify Azure infrastructure.

### 1. Navigate to the Terraform directory

```bash
cd ~/clouddrive/tf-az-004/Day01-Fundamentals/03-Variables-and-Outputs/terraform
pwd
```

### 2. Verify Terraform and provider versions

```bash
terraform version
```

Required versions: Terraform CLI 1.12.2 and AzureRM provider 4.74.0.
Do not upgrade either version during this course.

### 3. Inspect the configuration directory

```bash
ls -la
```

### 4. Review the Terraform version constraints

```bash
cat versions.tf
```

Confirm Terraform is pinned to 1.12.2 and AzureRM to 4.74.0.

### 5. Review the Azure provider configuration

```bash
cat provider.tf
```

### 6. Review the input variables

```bash
cat variables.tf
```

Identify the variable types, descriptions, defaults and validation rules.

### 7. Review the example variable file

```bash
cat terraform.tfvars.example
```

### 8. Review your actual variable values

```bash
cat terraform.tfvars
```

Confirm that the resource group and student number match your allocation.

### 9. Review the main configuration and outputs

```bash
cat main.tf
```

The configuration defines six outputs:
- resource_group_name
- resource_group_location
- location_matches_expected
- environment
- student_number
- subscription_id

### 10. Inspect the provider lock file

```bash
cat .terraform.lock.hcl
```

Confirm that AzureRM is locked to version 4.74.0.

### 11. Initialise Terraform

```bash
terraform init -lockfile=readonly
```

Expected result: Terraform initialises successfully using the locked provider version.

### 12. Check Terraform formatting

```bash
terraform fmt -check -recursive
```

Expected result: no formatting errors.

### 13. Validate the configuration

```bash
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```

### 14. Check Terraform state

```bash
terraform state list
```

At this stage, no valid Terraform state or managed resources should be present.

### 15. Inspect the working directory

```bash
ls -la
```

Do not configure remote state in this lab.

### 16. Verify Azure authentication

```bash
az account show --output table
```

Confirm that you are authenticated to the assigned training subscription.

### 17. Verify your assigned resource group

```bash
az group show \
  --name YOUR_ASSIGNED_RESOURCE_GROUP \
  --query "{Name:name, Location:location, ProvisioningState:properties.provisioningState}" \
  --output table
```

Replace rg-tf004-student01 with your own assigned resource group if necessary.

Confirm that its location is norwayeast and its provisioning state is Succeeded.

### 18. Generate a Terraform plan

```bash
terraform plan
```

Review the six output values. No infrastructure changes should be proposed.

### 19. Override a variable using the command line

```bash
terraform plan -var="environment=development"
```

Confirm that the environment output changes from training to development.

The command-line value takes precedence over terraform.tfvars.

### 20. Set an environment variable

```bash
export TF_VAR_environment="test"
echo $TF_VAR_environment
terraform plan
```

The environment output should remain training because terraform.tfvars takes precedence over the environment variable.

### 21. Override the environment variable using the command line

```bash
terraform plan -var="environment=development"
```

The output should now show development.

### 22. Test environment variable validation

```bash
terraform plan -var="environment=staging"
```

Expected result: Terraform rejects staging because it is not in the permitted list.

### 23. Test resource group name validation

```bash
terraform plan -var="resource_group_name=invalid-rg"
```

Expected result: Terraform rejects the resource group name because it does not match the required naming pattern.

### 24. Test student number validation

```bash
terraform plan -var="student_number=15"
```

Expected result: Terraform rejects the value because the student number must be between 1 and 12.

### 25. Remove the temporary environment variable

```bash
unset TF_VAR_environment
echo $TF_VAR_environment
```

Expected result: the second command displays no value.

### 26. Confirm the default variable values

```bash
terraform plan
```

Confirm that the original values are restored:
- environment: training
- resource group: your assigned student resource group
- location: norwayeast
- location_matches_expected: true
- student_number: your assigned student number

### 27. Confirm there is no valid Terraform state

```bash
terraform state list
```

The command should report that no valid state file was found.
A zero-byte state file, if present, is not a valid Terraform state file.

### 28. Final verification

```bash
terraform version
terraform validate
```

Confirm Terraform 1.12.2 and successful configuration validation.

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

```bash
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


The Azure data sources retrieve information about existing Azure resources and the authenticated subscription. They do not create or modify those resources.
