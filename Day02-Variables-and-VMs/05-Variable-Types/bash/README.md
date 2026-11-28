# Lab 05 – Terraform Variable Types (Bash)

## Objective
Declare and use primitive and complex Terraform input variable types.

**Associate 004 alignment:** 4c (input variables and outputs), 4d (complex types).
Supporting practice: 2a, 2b and 3a–3g.

## 1. Verify the environment
From the repository root:

```bash
cd "/home/student01/clouddrive/tf-az-004"
terraform version
az account show --output table
```

Terraform must be exactly 1.12.2.

## 2. Initialise and validate

```bash
cd "/home/student01/clouddrive/tf-az-004/Day02-Variables-and-VMs/05-Variable-Types/terraform"
terraform init
terraform fmt -check
terraform validate
```

If formatting fails, run `terraform fmt`, then repeat the checks.

## 3. Identify the variable types

Inspect `variables.tf` and identify:

| Variable | Type |
|---|---|
| `environment` | string |
| `vm_count` | number |
| `enable_monitoring` | bool |
| `vm_sizes` | list(string) |
| `resource_tags` | map(string) |
| `vm_configuration` | object |

Primitive types: `string`, `number`, `bool`.
Collection/structural examples: `list`, `map`, `object`.

## 4. Review the plan and outputs

```bash
terraform plan
terraform plan -var="environment=testing" -var="vm_count=3"
```

The plan should report **No changes** because this exercise declares no managed resources. The output values in the plan show the defaults and then the overrides.

Terraform outputs are normally recorded in state after `terraform apply`. Do not apply in this lab: no resources or state outputs are required. Use the plan output to inspect values.

## Expected result
- Initialisation and validation succeed.
- `.terraform.lock.hcl` selects `hashicorp/azurerm` 4.74.0.
- All six variable types are identified.
- The override plan displays `testing` and `3`.
- No Azure resources are created.

## Exam checkpoint
1. Which type represents true/false?
2. How does a list differ from a map?
3. How does an object differ from a map?
4. How is an input variable referenced in an expression?
5. What is the purpose of an output block?

## Cleanup
No Azure resources are deployed. Keep `.terraform.lock.hcl`; do not commit `.terraform/`, state files, plans or local variable files.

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
