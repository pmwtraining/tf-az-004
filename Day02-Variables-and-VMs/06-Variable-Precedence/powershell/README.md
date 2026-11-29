# Module 06 – PowerShell Instructions

## 1. Set the working directory

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day02-Variables-and-VMs/06-Variable-Precedence/terraform"
Get-Location
```

## 2. Verify Terraform

```powershell
terraform version
```

Confirm the first line reports `Terraform v1.12.2`. Stop if it does not.

## 3. Initialise and validate

```powershell
terraform init
terraform fmt -check -recursive
terraform validate
```

Inspect the selected provider version:

```powershell
terraform providers
Select-String -Path ".terraform.lock.hcl" -Pattern 'version = "4.74.0"'
```

Confirm AzureRM is 4.74.0. Keep `.terraform.lock.hcl`.

## 4. Observe automatic file precedence

Remove the demonstration environment variable if it exists:

```powershell
Remove-Item Env:TF_VAR_precedence_demo -ErrorAction SilentlyContinue
terraform plan
```

In the output, find `precedence_demo`. Expected value:

`08-auto-tfvars-20`

The `20-higher.auto.tfvars` file wins because automatic variable files are processed in lexical order.

## 5. Compare environment variable precedence

```powershell
$env:TF_VAR_precedence_demo = "09-environment-variable"
terraform plan
```

Expected value remains:

`08-auto-tfvars-20`

The automatically loaded variable definition files have higher precedence than `TF_VAR_` environment variables.

## 6. Override with CLI variable files

```powershell
terraform plan -var-file="cli-first.tfvars" -var-file="cli-last.tfvars"
```

Expected value:

`11-cli-var-file-last`

Reverse the order:

```powershell
terraform plan -var-file="cli-last.tfvars" -var-file="cli-first.tfvars"
```

Expected value:

`10-cli-var-file-first`

The later CLI assignment wins.

## 7. Override with -var

```powershell
terraform plan -var-file="cli-last.tfvars" -var="precedence_demo=12-cli-var-last"
```

Expected value:

`12-cli-var-last`

## 8. Clean up the shell environment

```powershell
Remove-Item Env:TF_VAR_precedence_demo -ErrorAction SilentlyContinue
```

## 9. Safety

Do not run `terraform apply`. This lab is configuration-only and requires no Azure resource deployment.
