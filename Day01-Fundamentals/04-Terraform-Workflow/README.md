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

## Supporting instructions

- Bash: see the bash/ directory.
- PowerShell: see the powershell/ directory.
- Screenshot evidence: see SCREENSHOTS.md.
