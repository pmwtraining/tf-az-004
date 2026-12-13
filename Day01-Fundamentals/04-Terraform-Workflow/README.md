# Lab04 - Terraform Workflow

## Overview

This lab introduces the Terraform workflow for managing Azure infrastructure. You will configure Terraform, initialize the working directory, validate configuration, create and review an execution plan, deploy a resource, inspect Terraform state, make a configuration change, and safely remove the resource.

The lab uses an Azure Storage Account deployed into your assigned student resource group.

Terraform state remains local throughout this lab. Azure remote state is introduced later in the course.

## Learning objectives

By completing this lab, you will be able to:

- Verify the installed Terraform CLI version.
- Initialize a Terraform working directory.
- Understand the purpose of the provider dependency lock file.
- Format and validate Terraform configuration.
- Generate and inspect an execution plan.
- Apply a reviewed Terraform plan.
- Inspect Terraform state and output values.
- Modify infrastructure through a configuration change.
- Destroy lab-created infrastructure without deleting the student resource group.

## Prerequisites

Before starting, ensure that:

- You can access Azure Cloud Shell.
- You are using your assigned Azure student account.
- You have selected the training subscription.
- Your assigned student resource group already exists.
- You know your assigned resource group name.
- You have completed the earlier Terraform fundamentals labs.

## Course standards

| Component | Required version or setting |
|---|---|
| Terraform CLI | 1.12.2 |
| AzureRM provider | 4.74.0 |
| Provider source | hashicorp/azurerm |
| Azure region | norwayeast |
| Terraform state | Local |

The configuration pins the Terraform CLI and AzureRM provider versions. The provider lock file must be retained and committed with the course configuration.

Do not routinely run terraform init -upgrade. This can change provider selections and the dependency lock file.

## Lab structure

| Folder or file | Purpose |
|---|---|
| bash/ | Bash instructions |
| powershell/ | PowerShell instructions |
| terraform/ | Terraform configuration and example variables file |
| images/ | Lab screenshots |
| SCREENSHOTS.md | Screenshot evidence checklist |

Follow the instructions for your selected shell. Bash and PowerShell procedures are documented separately.

## Lab activities

### 1. Verify the environment

Confirm the Terraform version, Azure account, active subscription, and working directory.

### 2. Initialize Terraform

Initialize the working directory and download the required provider. Review the generated dependency lock file.

### 3. Format and validate

Run terraform fmt to format the configuration, then run terraform fmt -check and terraform validate. Resolve any errors before continuing.

### 4. Create and review a plan

Generate a Terraform execution plan using terraform plan -out=lab04.tfplan. Inspect the saved plan using terraform show lab04.tfplan. Confirm that the plan creates only the intended Storage Account in your assigned resource group.

### 5. Apply the plan

Review the plan before applying it. Proceed only after you have confirmed that the proposed changes are correct.

### 6. Inspect state and outputs

Inspect the Terraform state and output values. Compare the Terraform results with the resource visible in Azure.

### 7. Modify the configuration

Change the Storage Account replication setting from LRS to GRS. Generate and review a new plan, confirm that Terraform proposes an in-place update, and apply it. Verify the GRS setting in Azure.

### 8. Restore the original configuration

Change the replication setting from GRS back to LRS. Review and apply the plan, then verify that the original LRS configuration has been restored.

### 9. Destroy the lab resource

Generate and review a destroy plan. Confirm that it targets only the Storage Account created by this lab. Apply the reviewed plan and verify that the Storage Account has been removed.

## Validation

Use the following commands at the appropriate stages of the lab:

```shell
terraform version
terraform providers
terraform fmt -check
terraform validate
terraform plan
terraform show
terraform state list
terraform output
```

Successful validation should confirm the required Terraform and provider versions, correctly formatted configuration, and a valid execution plan.

## Expected results

By the end of the lab, you should have demonstrated the complete Terraform workflow: initialization, validation, planning, applying, inspecting state, updating infrastructure, and destroying the lab-created resource.

The Azure Storage Account should be removed during cleanup. Your assigned student resource group must remain in place.

## Safety and cost awareness

- Azure resources can incur charges while deployed.
- Review every execution plan before applying it.
- Use only your assigned student resource group.
- Do not modify or delete resources belonging to other students.
- Do not destroy the assigned student resource group.
- Complete the cleanup procedure at the end of the lab.

## Files that must not be committed

The following are student-specific or temporary files and must remain excluded from Git:

- terraform.tfvars
- Terraform state files
- Saved Terraform plan files
- The .terraform working directory

The .terraform.lock.hcl dependency lock file is part of the course configuration and should be committed.

## Troubleshooting

If Terraform initialization fails, check the Terraform version, provider configuration, Azure access, and network connectivity.

If validation fails, review the reported file and line number and correct the configuration before planning.

If Azure reports an authorization or subscription error, confirm that you are signed in with the correct student account and have selected the training subscription.

If a Storage Account name is unavailable, choose another name that satisfies the naming rules in the Terraform variable validation.

## Completion checklist

- [ ] Terraform CLI version verified.
- [ ] Azure account and subscription verified.
- [ ] Terraform initialized successfully.
- [ ] Dependency lock file generated.
- [ ] Configuration formatted and validated.
- [ ] Execution plan reviewed.
- [ ] Storage Account deployed and verified.
- [ ] Terraform state and outputs inspected.
- [ ] Configuration change applied and verified.
- [ ] Original configuration restored.
- [ ] Storage Account destroyed and deletion verified.
- [ ] Student resource group retained.

## Screenshot evidence

### Bash evidence

![terraform working directory](images/01-bash-terraform-working-directory.png)

![terraform version](images/02-bash-terraform-version.png)

![version constraints](images/04-bash-version-constraints.png)

![azurerm provider configuration](images/05-bash-azurerm-provider-configuration.png)

![main terraform configuration](images/09-bash-main-terraform-configuration.png)

![provider lock file](images/11-bash-provider-lock-file.png)

![terraform init](images/12-bash-terraform-init.png)

![terraform format check](images/13-bash-terraform-format-check.png)

![terraform validation](images/14-bash-terraform-validation.png)

![04 plan apply](images/bash-04-plan-apply.png)

![05 azure verification](images/bash-05-azure-verification.png)

![06 cleanup](images/bash-06-cleanup.png)

### PowerShell evidence

![terraform working directory](images/01-powershell-terraform-working-directory.png)

![terraform version](images/02-powershell-terraform-version.png)

![version constraints](images/04-powershell-version-constraints.png)

![azurerm provider configuration](images/05-powershell-azurerm-provider-configuration.png)

![provider lock file](images/10-powershell-provider-lock-file.png)

![terraform init](images/11-powershell-terraform-init.png)

![terraform format check](images/12-powershell-terraform-format-check.png)

![terraform validation](images/13-powershell-terraform-validation.png)

![04 plan apply](images/powershell-04-plan-apply.png)

![05 azure verification](images/powershell-05-azure-verification.png)

![06 cleanup](images/powershell-06-cleanup.png)

## Supporting instructions
- Bash: see the bash/ directory.
- PowerShell: see the powershell/ directory.
- Screenshot evidence: see SCREENSHOTS.md.

<!-- PMWI-DAY01-SCREENSHOTS:START -->

## Screenshot evidence and visual references

This section consolidates the module's SCREENSHOTS.md checklist into the lab README. The checklist content is preserved, and available image files are embedded below.

# Lab04 - Screenshot Evidence Checklist

## 1. Reused baseline evidence from Lab03

These screenshots demonstrate the common Terraform environment and configuration steps.
They have been copied into the Lab04 images directory without changing the originals.

| Shell | Screenshot |
|---|---|
| Bash | 01-bash-terraform-working-directory.png |
| Bash | 02-bash-terraform-version.png |
| Bash | 04-bash-version-constraints.png |
| Bash | 05-bash-azurerm-provider-configuration.png |
| Bash | 09-bash-main-terraform-configuration.png |
| Bash | 11-bash-provider-lock-file.png |
| Bash | 12-bash-terraform-init.png |
| Bash | 13-bash-terraform-format-check.png |
| Bash | 14-bash-terraform-validation.png |
| PowerShell | 01-powershell-terraform-working-directory.png |
| PowerShell | 02-powershell-terraform-version.png |
| PowerShell | 04-powershell-version-constraints.png |
| PowerShell | 05-powershell-azurerm-provider-configuration.png |
| PowerShell | 10-powershell-provider-lock-file.png |
| PowerShell | 11-powershell-terraform-init.png |
| PowerShell | 12-powershell-terraform-format-check.png |
| PowerShell | 13-powershell-terraform-validation.png |

## 2. New Lab04 evidence captured

All six screenshots are present in the images directory.

### Bash

| Number | Filename | Evidence | Complete |
|---|---|---|---|
| 01 | bash-04-plan-apply.png | Saved Terraform plan displayed; does not independently prove apply | [x] |
| 02 | bash-05-azure-verification.png | Azure Storage Account verification | [x] |
| 03 | bash-06-cleanup.png | Terraform cleanup and Azure deletion verification | [x] |

### PowerShell

| Number | Filename | Evidence | Complete |
|---|---|---|---|
| 01 | powershell-04-plan-apply.png | Saved Terraform plan displayed; does not independently prove apply | [x] |
| 02 | powershell-05-azure-verification.png | Azure Storage Account verification | [x] |
| 03 | powershell-06-cleanup.png | Terraform cleanup and Azure deletion verification | [x] |

## 3. Screenshot standards

- Save all screenshots in the images/ directory.
- Use genuine terminal or Azure Portal evidence.
- Keep commands and output readable.
- Redact credentials, tokens and secrets.
- Do not include Terraform state files, saved plans or credentials.
- Retain the Bash and PowerShell filename prefixes.

## 4. Instructor verification

- [x] Baseline Bash screenshots present.
- [x] Baseline PowerShell screenshots present.
- [x] Terraform CLI version 1.12.2 verified.
- [x] AzureRM provider version 4.74.0 verified.
- [x] Storage Account deployment completed during the practical exercise.
- [x] LRS-to-GRS modification completed.
- [x] GRS-to-LRS restoration completed.
- [x] Storage Account destruction completed.
- [x] Student resource group retained.

## 5. Evidence clarification

The Bash and PowerShell plan screenshots show saved Terraform plans only. They do not independently prove successful deployment.

The Storage Account was successfully deployed, its replication configuration was changed from LRS to GRS and restored to LRS, and the resource was subsequently destroyed during the practical exercise.

Azure verification and cleanup screenshots provide supporting evidence of the resource configuration and final deletion.

## Screenshot gallery

The following genuine lab captures are available with this lab. They are stored in the module's image/evidence folders.

### 01-bash-terraform-working-directory.png

![01-bash-terraform-working-directory.png](images/01-bash-terraform-working-directory.png)

### 02-bash-terraform-version.png

![02-bash-terraform-version.png](images/02-bash-terraform-version.png)

### 04-bash-version-constraints.png

![04-bash-version-constraints.png](images/04-bash-version-constraints.png)

### 05-bash-azurerm-provider-configuration.png

![05-bash-azurerm-provider-configuration.png](images/05-bash-azurerm-provider-configuration.png)

### 09-bash-main-terraform-configuration.png

![09-bash-main-terraform-configuration.png](images/09-bash-main-terraform-configuration.png)

### 11-bash-provider-lock-file.png

![11-bash-provider-lock-file.png](images/11-bash-provider-lock-file.png)

### 12-bash-terraform-init.png

![12-bash-terraform-init.png](images/12-bash-terraform-init.png)

### 13-bash-terraform-format-check.png

![13-bash-terraform-format-check.png](images/13-bash-terraform-format-check.png)

### 14-bash-terraform-validation.png

![14-bash-terraform-validation.png](images/14-bash-terraform-validation.png)

### 01-powershell-terraform-working-directory.png

![01-powershell-terraform-working-directory.png](images/01-powershell-terraform-working-directory.png)

### 02-powershell-terraform-version.png

![02-powershell-terraform-version.png](images/02-powershell-terraform-version.png)

### 04-powershell-version-constraints.png

![04-powershell-version-constraints.png](images/04-powershell-version-constraints.png)

### 05-powershell-azurerm-provider-configuration.png

![05-powershell-azurerm-provider-configuration.png](images/05-powershell-azurerm-provider-configuration.png)

### 10-powershell-provider-lock-file.png

![10-powershell-provider-lock-file.png](images/10-powershell-provider-lock-file.png)

### 11-powershell-terraform-init.png

![11-powershell-terraform-init.png](images/11-powershell-terraform-init.png)

### 12-powershell-terraform-format-check.png

![12-powershell-terraform-format-check.png](images/12-powershell-terraform-format-check.png)

### 13-powershell-terraform-validation.png

![13-powershell-terraform-validation.png](images/13-powershell-terraform-validation.png)

### bash-04-plan-apply.png

![bash-04-plan-apply.png](images/bash-04-plan-apply.png)

### bash-05-azure-verification.png

![bash-05-azure-verification.png](images/bash-05-azure-verification.png)

### bash-06-cleanup.png

![bash-06-cleanup.png](images/bash-06-cleanup.png)

### powershell-04-plan-apply.png

![powershell-04-plan-apply.png](images/powershell-04-plan-apply.png)

### powershell-05-azure-verification.png

![powershell-05-azure-verification.png](images/powershell-05-azure-verification.png)

### powershell-06-cleanup.png

![powershell-06-cleanup.png](images/powershell-06-cleanup.png)

<!-- PMWI-DAY01-SCREENSHOTS:END -->

<!-- PMWI-DAY01-INLINE-IMAGES:START -->

## Lab screenshot evidence

The screenshots below are embedded from this lab's images directory and retained alongside the lab instructions.

### Bash

![Bash - bash terraform working directory](images/01-bash-terraform-working-directory.png)

![Bash - bash terraform version](images/02-bash-terraform-version.png)

![Bash - bash version constraints](images/04-bash-version-constraints.png)

![Bash - bash azurerm provider configuration](images/05-bash-azurerm-provider-configuration.png)

![Bash - bash main terraform configuration](images/09-bash-main-terraform-configuration.png)

![Bash - bash provider lock file](images/11-bash-provider-lock-file.png)

![Bash - bash terraform init](images/12-bash-terraform-init.png)

![Bash - bash terraform format check](images/13-bash-terraform-format-check.png)

![Bash - bash terraform validation](images/14-bash-terraform-validation.png)

![Bash - bash 04 plan apply](images/bash-04-plan-apply.png)

![Bash - bash 05 azure verification](images/bash-05-azure-verification.png)

![Bash - bash 06 cleanup](images/bash-06-cleanup.png)

### PowerShell

![PowerShell - powershell terraform working directory](images/01-powershell-terraform-working-directory.png)

![PowerShell - powershell terraform version](images/02-powershell-terraform-version.png)

![PowerShell - powershell version constraints](images/04-powershell-version-constraints.png)

![PowerShell - powershell azurerm provider configuration](images/05-powershell-azurerm-provider-configuration.png)

![PowerShell - powershell provider lock file](images/10-powershell-provider-lock-file.png)

![PowerShell - powershell terraform init](images/11-powershell-terraform-init.png)

![PowerShell - powershell terraform format check](images/12-powershell-terraform-format-check.png)

![PowerShell - powershell terraform validation](images/13-powershell-terraform-validation.png)

![PowerShell - powershell 04 plan apply](images/powershell-04-plan-apply.png)

![PowerShell - powershell 05 azure verification](images/powershell-05-azure-verification.png)

![PowerShell - powershell 06 cleanup](images/powershell-06-cleanup.png)

<!-- PMWI-DAY01-INLINE-IMAGES:END -->

