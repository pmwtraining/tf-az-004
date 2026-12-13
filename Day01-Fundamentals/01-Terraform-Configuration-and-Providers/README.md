# Lab 01 – Terraform Configuration and Providers

## Overview

In this lab you will inspect a small Terraform configuration, initialise its provider, validate the configuration and review a plan against your authenticated Azure context.

This is an introductory, read-only lab. The configuration uses the AzureRM provider's `azurerm_client_config` data source to read details about the active Azure identity and subscription. It does **not** declare managed Azure resources.

**Safety rule:** Do not run `terraform apply` or `terraform destroy` in this lab. Do not change the backend to remote state. Terraform state remains local.

## Learning objectives

By the end of this lab, you should be able to:

1. Identify the Terraform settings block and required provider declaration.
2. Explain the provider source address and pinned provider version.
3. Explain the purpose of the AzureRM provider configuration.
4. Initialise a working directory with `terraform init`.
5. Explain the purpose of `.terraform.lock.hcl`.
6. Validate a configuration with `terraform validate`.
7. Review a plan and distinguish data-source reads from managed-resource changes.
8. Identify the active Azure subscription, tenant and client identity exposed by the data source.

## Prerequisites

- Access to the PMWI Azure training environment.
- Azure Cloud Shell with Bash or PowerShell.
- Azure CLI authenticated to the training tenant and intended training subscription.
- Terraform CLI **1.12.2**.
- Access to the course repository: `https://github.com/pmwtraining/tf-az-004`.

If Cloud Shell is not already authenticated, complete the Azure sign-in process provided by your instructor before continuing.

## Course technical standards

| Component | Required value |
|---|---|
| Terraform CLI | `1.12.2` |
| Terraform version constraint | `= 1.12.2` |
| AzureRM provider | `4.74.0` |
| Provider source | `hashicorp/azurerm` |
| State for this lab | Local |
| Azure region | Not applicable; this lab creates no resources |

The provider version is pinned in the configuration and recorded in `.terraform.lock.hcl`. Do not run `terraform init -upgrade` in this lab.

## Lab scenario

The Terraform configuration contains:

- `versions.tf` – declares the required Terraform CLI version and AzureRM provider source/version.
- `provider.tf` – configures the AzureRM provider.
- `main.tf` – declares the `azurerm_client_config.current` data source and outputs its subscription, tenant and client identifiers.

The `azurerm_client_config` data source reads the identity context used by the provider. It does not create an Azure resource.

## Exercise 1 – Locate the lab

From the repository root, change to the Terraform configuration directory:

```bash
cd Day01-Fundamentals/01-Terraform-Configuration-and-Providers/terraform
```

For PowerShell, use the same relative path with `Set-Location`.

## Exercise 2 – Verify the tool versions

Run:

```shell
terraform version
```

Confirm that the reported CLI version is exactly `1.12.2`.

If the version differs, stop and tell the instructor. Do not upgrade or downgrade Terraform yourself during the lab.

Check the Azure CLI context:

```shell
az account show --output table
```

Confirm that the displayed tenant and subscription are the training environment expected by your instructor. Do not paste subscription IDs or tenant details into public channels.

## Exercise 3 – Inspect the configuration

Open and read the three Terraform files:

- `versions.tf`
- `provider.tf`
- `main.tf`

Identify:

- The `required_version` constraint.
- The provider source address.
- The exact AzureRM provider version.
- The provider configuration.
- The data source and the three output declarations.

Do not edit the files unless instructed.

## Exercise 4 – Set the AzureRM subscription context

AzureRM provider 4.x requires a subscription ID. In this course lab, obtain it from the currently authenticated Azure CLI context and set it for the current shell session.

Bash:

```bash
export ARM_SUBSCRIPTION_ID="$(az account show --query id --output tsv)"
test -n "$ARM_SUBSCRIPTION_ID" && echo "ARM_SUBSCRIPTION_ID is set"
```

PowerShell:

```powershell
$env:ARM_SUBSCRIPTION_ID = (az account show --query id --output tsv).Trim()
if ([string]::IsNullOrWhiteSpace($env:ARM_SUBSCRIPTION_ID)) { throw "No Azure subscription is selected." }
"ARM_SUBSCRIPTION_ID is set for this PowerShell session."
```

This sets an environment variable for the current shell session only. It does not write credentials into the Terraform files.

## Exercise 5 – Initialise Terraform

Run:

```shell
terraform init -input=false -lockfile=readonly
```

Expected result:

- Terraform initialises the working directory.
- The AzureRM provider is selected at version `4.74.0`.
- The existing lock file is used without being changed.

If initialisation reports that the lock file needs updating, stop and inform the instructor. Do not use `-upgrade` or regenerate the lock file as a student workaround.

## Exercise 6 – Inspect provider selection and the lock file

Run:

```shell
terraform providers
```

Inspect `.terraform.lock.hcl` and confirm that it records:

- Provider: `registry.terraform.io/hashicorp/azurerm`
- Version: `4.74.0`

The lock file records the selected provider version and package checksums so that future initialisations can reproduce the provider selection.

## Exercise 7 – Validate the configuration

Run:

```shell
terraform validate
```

Expected result:

```text
Success! The configuration is valid.
```

Validation checks the configuration's syntax and internal consistency. It does not deploy infrastructure.

## Exercise 8 – Review the plan

Run:

```shell
terraform plan -input=false
```

Review the output. The plan may read the Azure client configuration data source and display the resulting output values.

There should be no managed Azure resources proposed for creation, modification or destruction. If the plan proposes any managed-resource changes, stop and ask the instructor to review the configuration before proceeding.

**Important:** The output values shown in the plan are planned values. Because this lab does not run `terraform apply`, they are not persisted as root outputs in Terraform state. Do not use `terraform output` as a verification step in this lab.

## Review questions

1. What is the purpose of the `terraform` settings block?
2. What does `required_version` constrain?
3. What is the full source address of the AzureRM provider?
4. Why is the provider version pinned?
5. What is the purpose of `provider.tf`?
6. What is a Terraform data source?
7. Does `azurerm_client_config` create an Azure resource?
8. What does `terraform init` do?
9. What information is recorded in `.terraform.lock.hcl`?
10. What does `terraform validate` check?
11. What is the difference between a data-source read and a managed-resource change in a plan?
12. Why are the output values not available through `terraform output` when this lab has not run `terraform apply`?

## Expected results and completion criteria

You have completed the lab when:

- Terraform CLI reports version `1.12.2`.
- Azure CLI shows the intended training subscription.
- `terraform init -lockfile=readonly` completes successfully.
- `terraform providers` identifies AzureRM `4.74.0`.
- `.terraform.lock.hcl` remains unchanged.
- `terraform validate` succeeds.
- `terraform plan` contains no managed-resource creation, modification or destruction.
- You can explain the purpose of the data source, outputs and provider lock file.

## Troubleshooting

| Symptom | Check |
|---|---|
| Terraform version is not `1.12.2` | Stop and ask the instructor to correct the Cloud Shell environment. |
| Azure CLI is not signed in | Complete the instructor's Azure sign-in procedure, then rerun `az account show`. |
| Wrong subscription selected | Ask the instructor to confirm the correct training subscription before continuing. |
| Subscription ID is missing | Set `ARM_SUBSCRIPTION_ID` using the command for your current shell. |
| Provider initialisation fails | Check network access and the provider lock file; do not run `-upgrade`. |
| Lock file would change | Stop and ask the instructor to investigate. |
| Validation fails | Check that you are in the lab's `terraform` directory and that the supplied files have not been modified. |
| Plan proposes managed-resource changes | Stop; do not apply the plan. Ask the instructor to inspect the configuration. |

## Safety and cleanup

- Do not run `terraform apply`.
- Do not run `terraform destroy`.
- Do not run `terraform init -upgrade`.
- Do not configure a remote backend in this lab.
- Do not delete or regenerate `.terraform.lock.hcl`.
- Do not commit `.terraform/`, state files, credentials or secrets.
- No Azure resources are created by the supplied configuration, so there is no infrastructure cleanup step.

**End of Lab 01.**

## Screenshot evidence

![01 cloud shell environment](images/01-cloud-shell-environment.png)

![02 terraform version](images/02-terraform-version.png)

![03 configuration files](images/03-configuration-files.png)

![04 terraform init](images/04-terraform-init.png)

![05 provider version](images/05-provider-version.png)

![06 lock file](images/06-lock-file.png)

![07 terraform validate](images/07-terraform-validate.png)

![08 terraform plan](images/08-terraform-plan.png)

<!-- PMWI-DAY01-SCREENSHOTS:START -->

## Screenshot evidence and visual references

This section consolidates the module's SCREENSHOTS.md checklist into the lab README. The checklist content is preserved, and available image files are embedded below.

# Lab 01 – Screenshot Evidence

The following screenshots document the student workflow. The existing image files are retained in `images/`.

## Required screenshots

| File | Evidence to show |
|---|---|
| `03-configuration-files.png` | The supplied `versions.tf`, `provider.tf` and `main.tf` configuration. |
| `04-terraform-init.png` | Successful `terraform init -input=false -lockfile=readonly`. |
| `05-provider-version.png` | Provider selection showing AzureRM `4.74.0`. |
| `06-lock-file.png` | `.terraform.lock.hcl` showing the AzureRM provider version and checksums. |
| `07-terraform-validate.png` | Successful `terraform validate`. |
| `08-terraform-plan.png` | Plan output showing the data-source read and no managed-resource changes. |

## Capture requirements

- Capture the actual Cloud Shell output; do not fabricate or edit command results.
- Ensure the Terraform CLI version is readable in screenshot 02.
- Ensure AzureRM provider version `4.74.0` is readable in screenshots 05 and 06.
- Screenshot 08 must show that no managed Azure resources are proposed for creation, modification or destruction.
- Do not run `terraform apply` or `terraform destroy` to obtain evidence.
- Do not expose passwords, access tokens, client secrets, private keys or other credentials.
- Avoid exposing personal account information. If subscription or tenant identifiers are visible, redact them before publishing screenshots outside the classroom.
- Keep the original image filenames so the Markdown references remain valid.

## Embedded evidence



![Terraform configuration files](images/03-configuration-files.png)

![Terraform init](images/04-terraform-init.png)

![AzureRM provider version](images/05-provider-version.png)

![Provider lock file](images/06-lock-file.png)

![Terraform validate](images/07-terraform-validate.png)

![Terraform plan](images/08-terraform-plan.png)

## Screenshot gallery

The following genuine lab captures are available with this lab. They are stored in the module's image/evidence folders.

_No matching screenshot image files were found in this module's images/ or vidence/ directory. The evidence checklist is retained below; add the genuine captures when available._

<!-- PMWI-DAY01-SCREENSHOTS:END -->

<!-- PMWI-DAY01-INLINE-IMAGES:START -->

## Lab screenshot evidence

The screenshots below are embedded from this lab's images directory and retained alongside the lab instructions.

### Additional lab screenshots

![configuration files](images/03-configuration-files.png)

![terraform init](images/04-terraform-init.png)

![provider version](images/05-provider-version.png)

![lock file](images/06-lock-file.png)

![terraform validate](images/07-terraform-validate.png)

![terraform plan](images/08-terraform-plan.png)

<!-- PMWI-DAY01-INLINE-IMAGES:END -->

