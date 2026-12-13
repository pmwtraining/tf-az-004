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

### Bash evidence

![terraform working directory](images/01-bash-terraform-working-directory.png)

![terraform version](images/02-bash-terraform-version.png)

![terraform directory contents](images/03-bash-terraform-directory-contents.png)

![version constraints](images/04-bash-version-constraints.png)

![azurerm provider configuration](images/05-bash-azurerm-provider-configuration.png)

![variable definitions](images/06-bash-variable-definitions.png)

![example variable values](images/07-bash-example-variable-values.png)

![student variable values](images/08-bash-student-variable-values.png)

![main terraform configuration](images/09-bash-main-terraform-configuration.png)

![terraform version constraints](images/10-bash-terraform-version-constraints.png)

![provider lock file](images/11-bash-provider-lock-file.png)

![terraform init](images/12-bash-terraform-init.png)

![terraform format check](images/13-bash-terraform-format-check.png)

![terraform validation](images/14-bash-terraform-validation.png)

![no existing terraform state](images/15-bash-no-existing-terraform-state.png)

![terraform directory state check](images/16-bash-terraform-directory-state-check.png)

![azure subscription verification](images/17-bash-azure-subscription-verification.png)

![student resource group verification](images/18-bash-student-resource-group-verification.png)

![terraform plan output](images/19-bash-terraform-plan-output.png)



![command-line variable override](images/20-bash-command-line-variable-override.png)

![environment variable precedence](images/20-bash-environment-variable-precedence.png)

![environment variable precedence](images/21-bash-environment-variable-precedence.png)

![command line variable override](images/22-bash-command-line-variable-override.png)

![invalid environment validation](images/23-bash-invalid-environment-validation.png)

![invalid resource group validation](images/24-bash-invalid-resource-group-validation.png)

![invalid student number validation](images/25-bash-invalid-student-number-validation.png)

![default variable values](images/27-bash-default-variable-values.png)

![no terraform state confirmation](images/28-bash-no-terraform-state-confirmation.png)

### PowerShell evidence

![terraform working directory](images/01-powershell-terraform-working-directory.png)

![terraform version](images/02-powershell-terraform-version.png)

![terraform directory contents](images/03-powershell-terraform-directory-contents.png)

![version constraints](images/04-powershell-version-constraints.png)

![azurerm provider configuration](images/05-powershell-azurerm-provider-configuration.png)

![variable definitions](images/06-powershell-variable-definitions.png)

![example variable values](images/07-powershell-example-variable-values.png)

![student variable values](images/08-powershell-student-variable-values.png)

![main terraform configuration](images/09-powershell-main-terraform-configuration.png)

![provider lock file](images/10-powershell-provider-lock-file.png)

![terraform init](images/11-powershell-terraform-init.png)

![terraform format check](images/12-powershell-terraform-format-check.png)

![terraform validation](images/13-powershell-terraform-validation.png)

![no existing terraform state](images/14-powershell-no-existing-terraform-state.png)

![terraform directory state check](images/15-powershell-terraform-directory-state-check.png)

![azure subscription verification](images/16-powershell-azure-subscription-verification.png)

![student resource group verification](images/17-powershell-student-resource-group-verification.png)

![terraform plan output](images/18-powershell-terraform-plan-output.png)

![command line variable override](images/19-powershell-command-line-variable-override.png)

![environment variable precedence](images/20-powershell-environment-variable-precedence.png)

![command line variable override](images/21-powershell-command-line-variable-override.png)

![invalid environment validation](images/22-powershell-invalid-environment-validation.png)

![invalid resource group validation](images/23-powershell-invalid-resource-group-validation.png)

![invalid student number validation](images/24-powershell-invalid-student-number-validation.png)

![default variable values](images/26-powershell-default-variable-values.png)

![empty state file check](images/27-powershell-empty-state-file-check.png)

![final verification](images/28-powershell-final-verification.png)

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

<!-- PMWI-DAY01-SCREENSHOTS:START -->

## Screenshot evidence and visual references

This section consolidates the module's SCREENSHOTS.md checklist into the lab README. The checklist content is preserved, and available image files are embedded below.

# Lab03 – Screenshot Register

This register records the genuine screenshots captured while completing Lab03 – Variables and Outputs.

Save the screenshots in this directory:

`images/`

Use the filenames below. Keep Bash and PowerShell screenshots clearly identifiable.

## Screenshot handling

- Use screenshots captured from the actual student environment.
- Do not recreate terminal output or substitute illustrative images.
- Ensure the command and relevant result are readable.
- Redact subscription IDs, tenant IDs, credentials, access tokens and other sensitive information where appropriate.
- Do not include secrets or the contents of sensitive files.
- Mark an item complete only after the corresponding image has been copied into `images/` and checked.
- Screenshots currently held on a student's local computer must be transferred into `images/` before being marked complete.

## Bash screenshots

| No. | Filename | Evidence | Complete |
|---:|---|---|:---:|
| 01 | `01-bash-terraform-working-directory.png` | Lab03 Terraform working directory | [x] |
| 02 | `02-bash-terraform-version.png` | Terraform CLI 1.12.2 | [x] |
| 03 | `03-bash-terraform-directory-contents.png` | Terraform configuration directory contents | [x] |
| 04 | `04-bash-version-constraints.png` | Terraform and AzureRM version constraints | [x] |
| 05 | `05-bash-azurerm-provider-configuration.png` | AzureRM provider configuration | [x] |
| 06 | `06-bash-variable-definitions.png` | Input variable definitions and validation | [x] |
| 07 | `07-bash-example-variable-values.png` | Example variable values | [x] |
| 08 | `08-bash-student-variable-values.png` | Student-specific variable values | [x] |
| 09 | `09-bash-main-terraform-configuration.png` | Data sources and output definitions | [x] |
| 10 | `10-bash-terraform-version-constraints.png` | Terraform version configuration | [x] |
| 11 | `11-bash-provider-lock-file.png` | AzureRM provider lock file, version 4.74.0 | [x] |
| 12 | `12-bash-terraform-init.png` | Successful Terraform initialization | [x] |
| 13 | `13-bash-terraform-format-check.png` | Terraform formatting check | [x] |
| 14 | `14-bash-terraform-validation.png` | Successful Terraform validation | [x] |
| 15 | `15-bash-no-existing-terraform-state.png` | Initial Terraform state inspection | [x] |
| 16 | `16-bash-terraform-directory-state-check.png` | Terraform working directory and state-file check | [x] |
| 17 | `17-bash-azure-subscription-verification.png` | Authenticated Azure subscription verification | [x] |
| 18 | `18-bash-student-resource-group-verification.png` | Assigned student resource group verification | [x] |
| 19 | `19-bash-terraform-plan-output.png` | Read-only plan and six output values | [x] |
| 20 | `20-bash-command-line-variable-override.png` | Command-line variable override | [x] |
| 21 | `21-bash-environment-variable-precedence.png` | TF_VAR environment variable and precedence | [x] |
| 22 | `22-bash-command-line-variable-override.png` | Command-line override takes precedence | [x] |
| 23 | `23-bash-invalid-environment-validation.png` | Invalid environment value rejected | [x] |
| 24 | `24-bash-invalid-resource-group-validation.png` | Invalid resource group name rejected | [x] |
| 25 | `25-bash-invalid-student-number-validation.png` | Invalid student number rejected | [x] |
| 26 | `26-bash-clear-environment-variable.png` | TF_VAR environment variable cleanup, if captured | [ ] |
| 27 | `27-bash-default-variable-values.png` | Plan using restored/default variable values | [x] |
| 28 | `28-bash-no-terraform-state-confirmation.png` | Confirmation that no valid Terraform state exists | [x] |

## PowerShell screenshots

| No. | Filename | Evidence | Complete |
|---:|---|---|:---:|
| 01 | `01-powershell-terraform-working-directory.png` | Lab03 Terraform working directory | [x] |
| 02 | `02-powershell-terraform-version.png` | Terraform CLI 1.12.2 | [x] |
| 03 | `03-powershell-terraform-directory-contents.png` | Terraform configuration directory contents | [x] |
| 04 | `04-powershell-version-constraints.png` | Terraform and AzureRM version constraints | [x] |
| 05 | `05-powershell-azurerm-provider-configuration.png` | AzureRM provider configuration | [x] |
| 06 | `06-powershell-variable-definitions.png` | Input variable definitions and validation | [x] |
| 07 | `07-powershell-example-variable-values.png` | Example variable values | [x] |
| 08 | `08-powershell-student-variable-values.png` | Student-specific variable values | [x] |
| 09 | `09-powershell-main-terraform-configuration.png` | Data sources and output definitions | [x] |
| 10 | `10-powershell-provider-lock-file.png` | AzureRM provider lock file, version 4.74.0 | [x] |
| 11 | `11-powershell-terraform-init.png` | Successful Terraform initialization | [x] |
| 12 | `12-powershell-terraform-format-check.png` | Terraform formatting check | [x] |
| 13 | `13-powershell-terraform-validation.png` | Successful Terraform validation | [x] |
| 14 | `14-powershell-no-existing-terraform-state.png` | Initial Terraform state inspection | [x] |
| 15 | `15-powershell-terraform-directory-state-check.png` | Terraform working directory and state-file check | [x] |
| 16 | `16-powershell-azure-subscription-verification.png` | Authenticated Azure subscription verification | [x] |
| 17 | `17-powershell-student-resource-group-verification.png` | Assigned student resource group verification | [x] |
| 18 | `18-powershell-terraform-plan-output.png` | Read-only plan and six output values | [x] |
| 19 | `19-powershell-command-line-variable-override.png` | Command-line variable override | [x] |
| 20 | `20-powershell-environment-variable-precedence.png` | TF_VAR environment variable and precedence | [x] |
| 21 | `21-powershell-command-line-variable-override.png` | Command-line override takes precedence | [x] |
| 22 | `22-powershell-invalid-environment-validation.png` | Invalid environment value rejected, if captured | [x] |
| 23 | `23-powershell-invalid-resource-group-validation.png` | Invalid resource group name rejected, if captured | [x] |
| 24 | `24-powershell-invalid-student-number-validation.png` | Invalid student number rejected, if captured | [x] |
| 25 | `25-powershell-clear-environment-variable.png` | TF_VAR environment variable cleanup, if captured | [ ] |
| 26 | `26-powershell-default-variable-values.png` | Plan using restored/default variable values | [x] |
| 27 | `27-powershell-empty-state-file-check.png` | Zero-byte state file and invalid state inspection | [x] |
| 28 | `28-powershell-final-verification.png` | Final Terraform version and validation checks | [x] |

## Completion summary

- [x] Bash screenshots transferred into `images/` (27 of 28).
- [x] PowerShell screenshots transferred into `images/` (27 of 28).
- [x] All functional screenshot evidence captured and transferred.
- [ ] Optional environment-variable cleanup screenshots (2 outstanding).
- [ ] Each screenshot checked individually for readability.
- [ ] Sensitive information checked and redacted where necessary.
- [x] Register reconciled against the files currently present.

**Evidence collected:** 55 genuine screenshots. The two outstanding entries relate only to optional environment-variable cleanup.

**Important:** A screenshot must not be marked complete merely because it was captured. It must first be copied into the repository's `images/` directory and checked.

## Screenshot gallery

The following genuine lab captures are available with this lab. They are stored in the module's image/evidence folders.

### 01-bash-terraform-working-directory.png

![01-bash-terraform-working-directory.png](images/01-bash-terraform-working-directory.png)

### 02-bash-terraform-version.png

![02-bash-terraform-version.png](images/02-bash-terraform-version.png)

### 03-bash-terraform-directory-contents.png

![03-bash-terraform-directory-contents.png](images/03-bash-terraform-directory-contents.png)

### 04-bash-version-constraints.png

![04-bash-version-constraints.png](images/04-bash-version-constraints.png)

### 05-bash-azurerm-provider-configuration.png

![05-bash-azurerm-provider-configuration.png](images/05-bash-azurerm-provider-configuration.png)

### 06-bash-variable-definitions.png

![06-bash-variable-definitions.png](images/06-bash-variable-definitions.png)

### 07-bash-example-variable-values.png

![07-bash-example-variable-values.png](images/07-bash-example-variable-values.png)

### 08-bash-student-variable-values.png

![08-bash-student-variable-values.png](images/08-bash-student-variable-values.png)

### 09-bash-main-terraform-configuration.png

![09-bash-main-terraform-configuration.png](images/09-bash-main-terraform-configuration.png)

### 10-bash-terraform-version-constraints.png

![10-bash-terraform-version-constraints.png](images/10-bash-terraform-version-constraints.png)

### 11-bash-provider-lock-file.png

![11-bash-provider-lock-file.png](images/11-bash-provider-lock-file.png)

### 12-bash-terraform-init.png

![12-bash-terraform-init.png](images/12-bash-terraform-init.png)

### 13-bash-terraform-format-check.png

![13-bash-terraform-format-check.png](images/13-bash-terraform-format-check.png)

### 14-bash-terraform-validation.png

![14-bash-terraform-validation.png](images/14-bash-terraform-validation.png)

### 15-bash-no-existing-terraform-state.png

![15-bash-no-existing-terraform-state.png](images/15-bash-no-existing-terraform-state.png)

### 16-bash-terraform-directory-state-check.png

![16-bash-terraform-directory-state-check.png](images/16-bash-terraform-directory-state-check.png)

### 17-bash-azure-subscription-verification.png

![17-bash-azure-subscription-verification.png](images/17-bash-azure-subscription-verification.png)

### 18-bash-student-resource-group-verification.png

![18-bash-student-resource-group-verification.png](images/18-bash-student-resource-group-verification.png)

### 19-bash-terraform-plan-output.png

![19-bash-terraform-plan-output.png](images/19-bash-terraform-plan-output.png)

### 20-bash-command-line-variable-override.png

![20-bash-command-line-variable-override.png](images/20-bash-command-line-variable-override.png)

### 21-bash-environment-variable-precedence.png

![21-bash-environment-variable-precedence.png](images/21-bash-environment-variable-precedence.png)

### 22-bash-command-line-variable-override.png

![22-bash-command-line-variable-override.png](images/22-bash-command-line-variable-override.png)

### 23-bash-invalid-environment-validation.png

![23-bash-invalid-environment-validation.png](images/23-bash-invalid-environment-validation.png)

### 24-bash-invalid-resource-group-validation.png

![24-bash-invalid-resource-group-validation.png](images/24-bash-invalid-resource-group-validation.png)

### 25-bash-invalid-student-number-validation.png

![25-bash-invalid-student-number-validation.png](images/25-bash-invalid-student-number-validation.png)

### 27-bash-default-variable-values.png

![27-bash-default-variable-values.png](images/27-bash-default-variable-values.png)

### 28-bash-no-terraform-state-confirmation.png

![28-bash-no-terraform-state-confirmation.png](images/28-bash-no-terraform-state-confirmation.png)

### 01-powershell-terraform-working-directory.png

![01-powershell-terraform-working-directory.png](images/01-powershell-terraform-working-directory.png)

### 02-powershell-terraform-version.png

![02-powershell-terraform-version.png](images/02-powershell-terraform-version.png)

### 03-powershell-terraform-directory-contents.png

![03-powershell-terraform-directory-contents.png](images/03-powershell-terraform-directory-contents.png)

### 04-powershell-version-constraints.png

![04-powershell-version-constraints.png](images/04-powershell-version-constraints.png)

### 05-powershell-azurerm-provider-configuration.png

![05-powershell-azurerm-provider-configuration.png](images/05-powershell-azurerm-provider-configuration.png)

### 06-powershell-variable-definitions.png

![06-powershell-variable-definitions.png](images/06-powershell-variable-definitions.png)

### 07-powershell-example-variable-values.png

![07-powershell-example-variable-values.png](images/07-powershell-example-variable-values.png)

### 08-powershell-student-variable-values.png

![08-powershell-student-variable-values.png](images/08-powershell-student-variable-values.png)

### 09-powershell-main-terraform-configuration.png

![09-powershell-main-terraform-configuration.png](images/09-powershell-main-terraform-configuration.png)

### 10-powershell-provider-lock-file.png

![10-powershell-provider-lock-file.png](images/10-powershell-provider-lock-file.png)

### 11-powershell-terraform-init.png

![11-powershell-terraform-init.png](images/11-powershell-terraform-init.png)

### 12-powershell-terraform-format-check.png

![12-powershell-terraform-format-check.png](images/12-powershell-terraform-format-check.png)

### 13-powershell-terraform-validation.png

![13-powershell-terraform-validation.png](images/13-powershell-terraform-validation.png)

### 14-powershell-no-existing-terraform-state.png

![14-powershell-no-existing-terraform-state.png](images/14-powershell-no-existing-terraform-state.png)

### 15-powershell-terraform-directory-state-check.png

![15-powershell-terraform-directory-state-check.png](images/15-powershell-terraform-directory-state-check.png)

### 16-powershell-azure-subscription-verification.png

![16-powershell-azure-subscription-verification.png](images/16-powershell-azure-subscription-verification.png)

### 17-powershell-student-resource-group-verification.png

![17-powershell-student-resource-group-verification.png](images/17-powershell-student-resource-group-verification.png)

### 18-powershell-terraform-plan-output.png

![18-powershell-terraform-plan-output.png](images/18-powershell-terraform-plan-output.png)

### 19-powershell-command-line-variable-override.png

![19-powershell-command-line-variable-override.png](images/19-powershell-command-line-variable-override.png)

### 20-powershell-environment-variable-precedence.png

![20-powershell-environment-variable-precedence.png](images/20-powershell-environment-variable-precedence.png)

### 21-powershell-command-line-variable-override.png

![21-powershell-command-line-variable-override.png](images/21-powershell-command-line-variable-override.png)

### 22-powershell-invalid-environment-validation.png

![22-powershell-invalid-environment-validation.png](images/22-powershell-invalid-environment-validation.png)

### 23-powershell-invalid-resource-group-validation.png

![23-powershell-invalid-resource-group-validation.png](images/23-powershell-invalid-resource-group-validation.png)

### 24-powershell-invalid-student-number-validation.png

![24-powershell-invalid-student-number-validation.png](images/24-powershell-invalid-student-number-validation.png)

### 26-powershell-default-variable-values.png

![26-powershell-default-variable-values.png](images/26-powershell-default-variable-values.png)

### 27-powershell-empty-state-file-check.png

![27-powershell-empty-state-file-check.png](images/27-powershell-empty-state-file-check.png)

### 28-powershell-final-verification.png

![28-powershell-final-verification.png](images/28-powershell-final-verification.png)

<!-- PMWI-DAY01-SCREENSHOTS:END -->

<!-- PMWI-DAY01-INLINE-IMAGES:START -->

## Lab screenshot evidence

The screenshots below are embedded from this lab's images directory and retained alongside the lab instructions.

### Bash

![Bash - bash terraform working directory](images/01-bash-terraform-working-directory.png)

![Bash - bash terraform version](images/02-bash-terraform-version.png)

![Bash - bash terraform directory contents](images/03-bash-terraform-directory-contents.png)

![Bash - bash version constraints](images/04-bash-version-constraints.png)

![Bash - bash azurerm provider configuration](images/05-bash-azurerm-provider-configuration.png)

![Bash - bash variable definitions](images/06-bash-variable-definitions.png)

![Bash - bash example variable values](images/07-bash-example-variable-values.png)

![Bash - bash student variable values](images/08-bash-student-variable-values.png)

![Bash - bash main terraform configuration](images/09-bash-main-terraform-configuration.png)

![Bash - bash terraform version constraints](images/10-bash-terraform-version-constraints.png)

![Bash - bash provider lock file](images/11-bash-provider-lock-file.png)

![Bash - bash terraform init](images/12-bash-terraform-init.png)

![Bash - bash terraform format check](images/13-bash-terraform-format-check.png)

![Bash - bash terraform validation](images/14-bash-terraform-validation.png)

![Bash - bash no existing terraform state](images/15-bash-no-existing-terraform-state.png)

![Bash - bash terraform directory state check](images/16-bash-terraform-directory-state-check.png)

![Bash - bash azure subscription verification](images/17-bash-azure-subscription-verification.png)

![Bash - bash student resource group verification](images/18-bash-student-resource-group-verification.png)

![Bash - bash terraform plan output](images/19-bash-terraform-plan-output.png)

![Bash - bash command line variable override](images/20-bash-command-line-variable-override.png)

![Bash - bash environment variable precedence](images/21-bash-environment-variable-precedence.png)

![Bash - bash command line variable override](images/22-bash-command-line-variable-override.png)

![Bash - bash invalid environment validation](images/23-bash-invalid-environment-validation.png)

![Bash - bash invalid resource group validation](images/24-bash-invalid-resource-group-validation.png)

![Bash - bash invalid student number validation](images/25-bash-invalid-student-number-validation.png)

![Bash - bash default variable values](images/27-bash-default-variable-values.png)

![Bash - bash no terraform state confirmation](images/28-bash-no-terraform-state-confirmation.png)

### PowerShell

![PowerShell - powershell terraform working directory](images/01-powershell-terraform-working-directory.png)

![PowerShell - powershell terraform version](images/02-powershell-terraform-version.png)

![PowerShell - powershell terraform directory contents](images/03-powershell-terraform-directory-contents.png)

![PowerShell - powershell version constraints](images/04-powershell-version-constraints.png)

![PowerShell - powershell azurerm provider configuration](images/05-powershell-azurerm-provider-configuration.png)

![PowerShell - powershell variable definitions](images/06-powershell-variable-definitions.png)

![PowerShell - powershell example variable values](images/07-powershell-example-variable-values.png)

![PowerShell - powershell student variable values](images/08-powershell-student-variable-values.png)

![PowerShell - powershell main terraform configuration](images/09-powershell-main-terraform-configuration.png)

![PowerShell - powershell provider lock file](images/10-powershell-provider-lock-file.png)

![PowerShell - powershell terraform init](images/11-powershell-terraform-init.png)

![PowerShell - powershell terraform format check](images/12-powershell-terraform-format-check.png)

![PowerShell - powershell terraform validation](images/13-powershell-terraform-validation.png)

![PowerShell - powershell no existing terraform state](images/14-powershell-no-existing-terraform-state.png)

![PowerShell - powershell terraform directory state check](images/15-powershell-terraform-directory-state-check.png)

![PowerShell - powershell azure subscription verification](images/16-powershell-azure-subscription-verification.png)

![PowerShell - powershell student resource group verification](images/17-powershell-student-resource-group-verification.png)

![PowerShell - powershell terraform plan output](images/18-powershell-terraform-plan-output.png)

![PowerShell - powershell command line variable override](images/19-powershell-command-line-variable-override.png)

![PowerShell - powershell environment variable precedence](images/20-powershell-environment-variable-precedence.png)

![PowerShell - powershell command line variable override](images/21-powershell-command-line-variable-override.png)

![PowerShell - powershell invalid environment validation](images/22-powershell-invalid-environment-validation.png)

![PowerShell - powershell invalid resource group validation](images/23-powershell-invalid-resource-group-validation.png)

![PowerShell - powershell invalid student number validation](images/24-powershell-invalid-student-number-validation.png)

![PowerShell - powershell default variable values](images/26-powershell-default-variable-values.png)

![PowerShell - powershell empty state file check](images/27-powershell-empty-state-file-check.png)

![PowerShell - powershell final verification](images/28-powershell-final-verification.png)

<!-- PMWI-DAY01-INLINE-IMAGES:END -->

