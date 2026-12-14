# Lab 05 – Terraform Variable Types (PowerShell)

## Objective
Declare and use Terraform primitive and complex input variable types.

**HashiCorp Associate 004 alignment:** 4c, 4d.

## 1. Confirm the environment

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004"
terraform version
az account show --output table
```

Confirm Terraform CLI is **1.12.2** and the active subscription is **Terraform**.

## 2. Review the configuration

```powershell
$Lab = "Day02-Variables-and-VMs/05-Variable-Types"
Set-Location "$Lab/terraform"
Get-ChildItem -File
Get-Content variables.tf
Get-Content outputs.tf
```

Identify the primitive types (`string`, `number`, `bool`) and complex types (`list(string)`, `map(string)`, and `object`).

## 3. Format, initialise and validate

```powershell
terraform fmt -check
terraform init -lockfile=readonly
terraform validate
terraform providers
```

The lock file must select `hashicorp/azurerm` version **4.74.0**.

## 4. Inspect the default values

```powershell
terraform plan
```

Review the planned output values. This lab defines no managed resources, so the plan must not propose infrastructure creation or modification.

## 5. Override input variables

```powershell
terraform plan -var="environment=testing" -var="vm_count=3"
```

Confirm the planned outputs show `environment = "testing"` and `vm_count = 3`. Other variables should retain their defaults.

## Expected result

- Terraform 1.12.2 and AzureRM 4.74.0 are selected.
- Formatting and validation succeed.
- The plan displays the default values, then the overridden values.
- No Azure resources are created.

## Exam checkpoint

Explain the difference between primitive and complex variable types, and how input variables are referenced in expressions.

**Do not run `terraform apply` or `terraform destroy` for this lab.**

## Lab safety – no deployment required

This lab is configuration-only and creates no Azure resources. Run
`terraform validate` and `terraform plan` to inspect the configuration and
variable values. **Do not run `terraform apply`; deployment is not required
for this lab.**

## Lab safety – no deployment required

This lab is configuration-only and creates no Azure resources. Run
`terraform validate` and `terraform plan` to inspect the configuration and
variable values. **Do not run `terraform apply`; deployment is not required
for this lab.**

## Lab safety – no deployment required

This lab is configuration-only: do not run terraform apply.
It creates no Azure resources. Use `terraform validate` and `terraform plan`
to inspect the configuration and variable values. Deployment is not required.
