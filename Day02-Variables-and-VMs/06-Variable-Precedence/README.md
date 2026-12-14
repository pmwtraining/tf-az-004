# Module 06 – Terraform Variable Precedence

## Objectives

By the end of this lab, students will be able to:

1. Explain how Terraform obtains root-module input variable values.
2. Identify the precedence of variable defaults, environment variables, variable definition files and CLI arguments.
3. Explain the lexical ordering of multiple `*.auto.tfvars` files.
4. Demonstrate that later `-var` and `-var-file` options override earlier CLI assignments.
5. Diagnose an unexpected variable value without changing the Terraform configuration.

## Prerequisites

- Completed Module 05 – Variable Types.
- Azure Cloud Shell with Bash or PowerShell.
- Terraform CLI exactly 1.12.2.
- Access to the course repository.
- No Azure deployment permissions are required for this lab.

## Important

This is a configuration-only exercise. Do not run `terraform apply`. The lab uses `terraform plan` to display the selected output value. No Azure resources are created.

The AzureRM provider is pinned to 4.74.0 to meet course standards. Provider registration is disabled in this lab.

## Terraform CLI precedence

For local CLI workflows, HashiCorp documents this order, from highest to lowest precedence:

1. `-var` and `-var-file` options on the command line, in the order provided.
2. `*.auto.tfvars` and `*.auto.tfvars.json` files, in lexical filename order.
3. `terraform.tfvars.json`.
4. `terraform.tfvars`.
5. Environment variables named `TF_VAR_<variable_name>`.
6. The `default` argument in the `variable` block.

HCP Terraform workspace variables and variable sets are outside the scope of this local CLI lab.

Official reference: [Terraform input variables – Assign values to variables](https://developer.hashicorp.com/terraform/language/values/variables).

## Lab tasks

1. Verify the working directory and Terraform version.
2. Initialise the configuration and confirm the lock file selects AzureRM 4.74.0.
3. Validate the configuration.
4. Run plans with the automatic variable files present and observe the winning value.
5. Set `TF_VAR_precedence_demo` and observe that the automatically loaded variable files take precedence over it.
6. Use `-var-file` and `-var` to override file and environment values.
7. Supply multiple CLI assignments and observe that the later CLI option wins.
8. Remove the environment variable and compare the result.

## Expected results

With the supplied files present, no environment variable and no CLI overrides, the winning value is:

`08-auto-tfvars-20`

This is because the two `.auto.tfvars` files are loaded in lexical order and `20-higher.auto.tfvars` is later.

With `TF_VAR_precedence_demo` set, the winning value remains `08-auto-tfvars-20`, because automatically loaded variable definition files have higher precedence than environment variables.

With `-var-file=cli-first.tfvars -var-file=cli-last.tfvars`, the winning value is `11-cli-var-file-last`.

With `-var-file=cli-last.tfvars -var="precedence_demo=12-cli-var-last"`, the winning value is `12-cli-var-last`.

## Validation

Run `terraform fmt -check -recursive`, `terraform validate`, and the plan commands in the selected shell guide. Do not apply.

## Troubleshooting

- If Terraform prompts for a value, check that the `default` remains in `variables.tf`.
- If a result differs, check the current directory, filenames, lexical order, environment variable and exact CLI flag order.
- If the provider version differs, inspect `.terraform.lock.hcl`; do not run `terraform init -upgrade` as a routine fix.
- If the environment variable remains set from a previous test, remove it before comparing results.

## Cleanup

Remove the `TF_VAR_precedence_demo` environment variable. The `.tfvars` files are deliberate lab inputs and should remain in place for the exercise. Do not run `terraform apply`.
