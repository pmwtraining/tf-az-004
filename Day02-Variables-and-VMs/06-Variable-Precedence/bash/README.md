# Module 06 – Bash Instructions

## 1. Set the working directory

```bash
cd "/home/student01/clouddrive/tf-az-004/Day02-Variables-and-VMs/06-Variable-Precedence/terraform"
pwd
```

## 2. Verify Terraform

```bash
terraform version
```

Confirm the first line reports `Terraform v1.12.2`. Stop if it does not.

## 3. Initialise and validate

```bash
terraform init
terraform fmt -check -recursive
terraform validate
```

Inspect the selected provider version:

```bash
terraform providers
grep -A 5 'provider "registry.terraform.io/hashicorp/azurerm"' .terraform.lock.hcl
```

Confirm AzureRM is 4.74.0. Keep `.terraform.lock.hcl`.

## 4. Observe automatic file precedence

Ensure the demonstration environment variable is not set:

```bash
unset TF_VAR_precedence_demo
terraform plan
```

In the output, find `precedence_demo`. Expected value:

`08-auto-tfvars-20`

The `20-higher.auto.tfvars` file wins because automatic variable files are processed in lexical order.

## 5. Compare environment variable precedence

```bash
export TF_VAR_precedence_demo="09-environment-variable"
terraform plan
```

Expected value remains:

`08-auto-tfvars-20`

The automatically loaded variable definition files have higher precedence than `TF_VAR_` environment variables.

## 6. Override with CLI variable files

```bash
terraform plan -var-file="cli-first.tfvars" -var-file="cli-last.tfvars"
```

Expected value:

`11-cli-var-file-last`

Reverse the order:

```bash
terraform plan -var-file="cli-last.tfvars" -var-file="cli-first.tfvars"
```

Expected value:

`10-cli-var-file-first`

The later CLI assignment wins.

## 7. Override with -var

```bash
terraform plan -var-file="cli-last.tfvars" -var="precedence_demo=12-cli-var-last"
```

Expected value:

`12-cli-var-last`

## 8. Clean up the shell environment

```bash
unset TF_VAR_precedence_demo
```

## 9. Safety

Do not run `terraform apply`. This lab is configuration-only and requires no Azure resource deployment.
