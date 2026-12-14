<!-- PMWI-DAY01-STEP-IMAGES:START -->

<!-- Screenshots are placed after the instructions for their mapped lab step. -->



<!-- Screenshot placement is explicitly mapped to the numbered lab instructions. -->

# Lab 01 – Bash Instructions

These instructions are for Azure Cloud Shell using **Bash**. Complete the steps in order. Do not run `apply`, `destroy` or `init -upgrade`.

## 1. Change to the Terraform directory

From the repository root:

```bash
cd Day01-Fundamentals/01-Terraform-Configuration-and-Providers/terraform
pwd
```

## 2. Verify Terraform

```bash
terraform version
```

Confirm the CLI version is exactly `1.12.2`. If it is different, stop and contact the instructor.

## 3. Verify Azure CLI authentication and subscription

```bash
az account show --output table
```

Confirm that the intended training subscription is selected.

AzureRM provider 4.x requires a subscription ID. Set it for this Bash session:

```bash
export ARM_SUBSCRIPTION_ID="$(az account show --query id --output tsv)"
test -n "$ARM_SUBSCRIPTION_ID" && echo "ARM_SUBSCRIPTION_ID is set"
```

If the variable is empty, stop and ask the instructor to check the Azure CLI context.

## 4. Inspect the configuration

```bash
cat versions.tf
cat provider.tf
cat main.tf
```

Confirm:

- Terraform constraint: `= 1.12.2`
- Provider source: `hashicorp/azurerm`
- AzureRM version: `= 4.74.0`
- Data source: `azurerm_client_config.current`


![bash: configuration files](../images/03-configuration-files.png)

## 5. Initialise using the committed lock file

```bash
terraform init -input=false -lockfile=readonly
```

The command must use the existing lock file. If Terraform reports that the lock file needs updating, stop and ask the instructor. Do not use `-upgrade`.


![bash: terraform init](../images/04-terraform-init.png)

## 6. Check provider selection and lock file

```bash
terraform providers
grep -A 5 'provider "registry.terraform.io/hashicorp/azurerm"' .terraform.lock.hcl
```

Confirm AzureRM version `4.74.0`.


![bash: provider version](../images/05-provider-version.png)

![bash: lock file](../images/06-lock-file.png)

## 7. Validate

```bash
terraform validate
```

Expected: `Success! The configuration is valid.`


![bash: terraform validate](../images/07-terraform-validate.png)

## 8. Review the plan

```bash
terraform plan -input=false
```

The data source may be read and output values may appear in the plan. No managed Azure resources should be created, modified or destroyed.

The outputs shown in the plan are not persisted in state because this lab does not run `terraform apply`. Do not use `terraform output` as a check.


![bash: terraform plan](../images/08-terraform-plan.png)

## Completion checklist

- [ ] Terraform CLI is `1.12.2`.
- [ ] Correct Azure training subscription is selected.
- [ ] `ARM_SUBSCRIPTION_ID` is set in this shell.
- [ ] `terraform init -lockfile=readonly` succeeds.
- [ ] AzureRM provider version is `4.74.0`.
- [ ] `terraform validate` succeeds.
- [ ] Plan proposes no managed-resource changes.
- [ ] `.terraform.lock.hcl` has not been changed.

## Safety

Do not run `terraform apply`, `terraform destroy` or `terraform init -upgrade`. Keep state local. Do not commit credentials, secrets, `.terraform/` or state files.

<!-- PMWI-DAY01-STEP-IMAGES:END -->
