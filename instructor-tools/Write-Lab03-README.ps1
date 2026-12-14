$ErrorActionPreference = "Stop"

$readmePath = Join-Path $PSScriptRoot "README.md"
$backupPath = Join-Path $PSScriptRoot "README.md.pre-lab03-update"

if ((Test-Path $readmePath) -and -not (Test-Path $backupPath)) {
    Copy-Item -Path $readmePath -Destination $backupPath
    Write-Host "Existing README backed up to README.md.pre-lab03-update"
}

$readme = @'
# Lab03 – Variables and Outputs

## Overview

This lab introduces Terraform input variables, variable validation, variable precedence and output values.

You will develop a reusable Terraform configuration that retrieves information about your assigned Azure resource group using Terraform data sources.

The lab also demonstrates how Terraform accepts variable values from different sources and how validation rules prevent incorrect input.

**This is a read-only lab. No Azure infrastructure will be created, modified or deleted.**

## Learning objectives

By the end of this lab, you will be able to:

- Declare Terraform input variables.
- Define variable types and descriptions.
- Configure default values.
- Apply variable validation rules.
- Supply values through `terraform.tfvars`.
- Override variables using command-line options.
- Set variables using environment variables.
- Explain Terraform variable precedence.
- Define and inspect output values.
- Retrieve existing Azure information using data sources.
- Initialise, format, validate and plan a Terraform configuration.
- Inspect Terraform state without creating infrastructure.

## Prerequisites

- Completed Lab02.
- Access to Azure Cloud Shell.
- Bash or PowerShell.
- An authenticated Azure CLI session.
- Terraform CLI **1.12.2**.
- AzureRM provider **4.74.0**.
- Access to your assigned student resource group.
- Access to the course Git repository.

**Version requirement:** Do not upgrade Terraform during this course. Version 1.12.2 is the mandatory baseline.

## Directory structure

```text
03-Variables-and-Outputs/
|
+-- README.md
+-- SCREENSHOTS.md
|
+-- bash/
|   +-- README.md
|
+-- powershell/
|   +-- README.md
|
+-- terraform/
|   +-- versions.tf
|   +-- provider.tf
|   +-- variables.tf
|   +-- main.tf
|   +-- terraform.tfvars.example
|   +-- .terraform.lock.hcl
|
+-- images/
    +-- Bash screenshots
    +-- PowerShell screenshots
```

## Lab instructions

Use the platform-specific instructions for your chosen shell:

- `bash/README.md` – Bash instructions.
- `powershell/README.md` – PowerShell instructions.

Both guides cover the same learning objectives and Terraform configuration. Complete the numbered steps in order.

## Terraform configuration

The Terraform configuration is held in the `terraform/` directory.

| File | Purpose |
|---|---|
| `versions.tf` | Pins Terraform CLI to 1.12.2 and AzureRM to 4.74.0. |
| `provider.tf` | Configures the AzureRM provider. |
| `variables.tf` | Declares input variables, types and validation rules. |
| `main.tf` | Reads the assigned resource group and current Azure client configuration, then defines outputs. |
| `terraform.tfvars.example` | Provides an example of student-specific variable values. |
| `.terraform.lock.hcl` | Records the selected provider version and checksums. |

The actual `terraform.tfvars` file contains student-specific values. It is deliberately excluded from Git and must not be committed.

## Azure data sources and outputs

This lab uses data sources to read existing Azure information. Data sources do not create or modify Azure resources.

The configuration retrieves the assigned student resource group and the current Azure client configuration.

The following output values are defined:

| Output | Description |
|---|---|
| `resource_group_name` | Name of the assigned student resource group. |
| `resource_group_location` | Azure region containing the resource group. |
| `location_matches_expected` | Indicates whether the resource group is in the expected region. |
| `environment` | Environment classification supplied through an input variable. |
| `student_number` | Student identifier supplied through an input variable. |
| `subscription_id` | Subscription used by the authenticated Azure session. |

Review the output values produced by `terraform plan`. Do not publish subscription identifiers or other sensitive information in screenshots.

## Variable precedence

Terraform uses the following variable precedence, from highest to lowest:

1. Command-line `-var` and `-var-file` options.
2. `*.auto.tfvars` and `*.auto.tfvars.json` files.
3. `terraform.tfvars` and `terraform.tfvars.json` files.
4. `TF_VAR_*` environment variables.
5. Variable default values.

The lab demonstrates that a command-line override takes precedence over `terraform.tfvars`, while a value in `terraform.tfvars` takes precedence over a `TF_VAR_*` environment variable.

## Validation exercises

The platform-specific guides include validation exercises using deliberately invalid values.

Examples include:

- An unsupported environment value.
- A resource group name that does not match the required naming convention.
- A student number outside the permitted range.

Terraform should reject these values and display the relevant validation error. These tests are expected failures and demonstrate that the variable validation rules are working.

## Lab restrictions and state management

**This lab is read-only.**

- Do not run `terraform apply`.
- Do not create, modify or delete Azure resources.
- Do not delete your assigned student resource group.
- Do not configure a remote backend in this lab.
- Keep Terraform state local for this exercise; remote state is covered in a later lab.
- Do not commit `terraform.tfvars`, Terraform state files or the `.terraform/` working directory.
- Do commit `.terraform.lock.hcl` with the course configuration.

A zero-byte `terraform.tfstate` file is not a valid Terraform state file. The state inspection exercise may therefore report that no valid state exists. Do not interpret the presence of an empty file as evidence that infrastructure has been deployed.

## Expected results

By the end of the lab, you should have:

- Confirmed Terraform CLI version 1.12.2.
- Confirmed AzureRM provider version 4.74.0.
- Initialised Terraform using the committed provider lock file.
- Checked Terraform formatting.
- Validated the configuration successfully.
- Retrieved information about your assigned Azure resource group.
- Reviewed all six output values.
- Demonstrated variable precedence.
- Observed validation errors for deliberately invalid inputs.
- Confirmed that no infrastructure changes have been made.

## Screenshots

Capture genuine screenshots as you complete the lab. Follow the checklist in `SCREENSHOTS.md`.

Save the Bash and PowerShell screenshots in the `images/` directory, using the filenames specified in the screenshot register.

Before adding screenshots to the repository, check that they do not expose credentials, access tokens or other sensitive information. Redact subscription identifiers where appropriate.

## Completion criteria

The lab is complete when:

- All 28 steps in the selected platform guide have been reviewed and completed where applicable.
- Terraform validation succeeds.
- Variable precedence is demonstrated and understood.
- Variable validation rejects the deliberately invalid values.
- The six output values are understood.
- No Azure infrastructure has been created or modified.
- Required screenshots have been captured and recorded in `SCREENSHOTS.md`.

## Further learning

The next labs build on these concepts. Keep your Terraform configuration and local working environment intact unless the instructor directs otherwise.
'@

Set-Content -Path $readmePath -Value $readme -Encoding utf8

Write-Host ""
Write-Host "Lab03 README created successfully:"
Write-Host $readmePath
Write-Host ""
Write-Host "Line count:"
(Get-Content -Path $readmePath).Count
Write-Host ""
Write-Host "Beginning of file:"
Get-Content -Path $readmePath -TotalCount 8
Write-Host ""
Write-Host "End of file:"
Get-Content -Path $readmePath -Tail 8
