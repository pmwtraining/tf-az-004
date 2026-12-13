# Lab02 – Azure Resource Groups

## Overview

Learn how to inspect an existing Azure Resource Group using Terraform.

This lab uses a Terraform data source. It does not create, modify or delete Azure infrastructure.

## Learning objectives

By completing this lab, students will be able to:

1. Identify an existing Azure Resource Group.
2. Configure the AzureRM provider.
3. Use a Terraform data source.
4. Define and supply input variables.
5. Inspect resource group attributes.
6. Validate and plan a Terraform configuration.
7. Interpret Terraform outputs.

## Prerequisites

- Completed Lab00 student environment setup.
- Azure Cloud Shell Bash.
- Authenticated Azure CLI session.
- Access to the assigned student resource group.
- Terraform CLI 1.12.2.
- AzureRM provider 4.74.0.

## Student resource group

Each student must use their assigned resource group.

Example:

    rg-tf004-student01

The example name must be changed for other students.

## Terraform configuration

The terraform directory contains:

- versions.tf – Terraform and provider version constraints.
- provider.tf – AzureRM provider configuration.
- variables.tf – Input variable definitions.
- main.tf – Resource group data source and outputs.
- terraform.tfvars.example – Example student configuration.
- terraform.tfvars – Local student configuration; do not commit.
- .terraform.lock.hcl – Locked provider selections.

## Exercise

Navigate to the Terraform directory:

    cd terraform

Initialise Terraform:

    ~/clouddrive/bin/terraform init

Inspect the provider:

    ~/clouddrive/bin/terraform providers

Validate the configuration:

    ~/clouddrive/bin/terraform validate

Create an execution plan:

    ~/clouddrive/bin/terraform plan

## Expected results

Terraform should:

- Locate the assigned student resource group.
- Report its name.
- Report its Azure region.
- Display its tags.
- Evaluate whether its region matches the expected location.

No infrastructure changes should be proposed.

## Verification

The expected region for this classroom exercise is:

    norwayeast

Students should compare the Terraform output with the Azure resource group details.

## Cleanup

No cleanup is required. This lab uses a data source and does not create Azure resources.

## Screenshot evidence

See [SCREENSHOTS.md](SCREENSHOTS.md).

Screenshots are stored in the images directory and must show genuine results from the student's environment.

## Screenshot Evidence

The following screenshots demonstrate the successful completion of this lab.

### 1. Cloud Shell Environment
![Cloud Shell environment](images/01-cloud-shell-environment.png)

### 2. Terraform Version
![Terraform CLI version](images/02-terraform-version.png)

### 3. Terraform Configuration
![Terraform configuration files](images/03-terraform-configuration.png)

### 4. Terraform Initialisation
![Terraform init](images/04-terraform-init.png)

### 5. AzureRM Provider Version
![AzureRM provider version](images/05-provider-version.png)

### 6. Dependency Lock File
![Terraform lock file](images/06-lock-file.png)

### 7. Terraform Validation
![Terraform validate](images/07-terraform-validate.png)

### 8. Terraform Plan
![Terraform plan](images/08-terraform-plan.png)

### 9. Resource Group Details
![Azure resource group details](images/09-resource-group-details.png)

<!-- PMWI-DAY01-SCREENSHOTS:START -->

## Screenshot evidence and visual references

This section consolidates the module's SCREENSHOTS.md checklist into the lab README. The checklist content is preserved, and available image files are embedded below.

# Lab02 – Azure Resource Groups: Screenshot Evidence

All screenshots must be genuine captures from the student's Azure Cloud Shell or Azure Portal session.

| No. | Screenshot | Evidence required |
|---|---|---|
| 01 | 03-terraform-configuration.png | Terraform configuration files |
| 02 | 04-terraform-init.png | Successful Terraform initialisation |
| 03 | 05-provider-version.png | AzureRM provider 4.74.0 |
| 04 | 06-lock-file.png | Generated .terraform.lock.hcl |
| 05 | 07-terraform-validate.png | Successful terraform validate |
| 06 | 08-terraform-plan.png | Successful read-only Terraform plan |
| 07 | 09-resource-group-details.png | Resource group details and location |
## Evidence standards

- Capture actual command output.
- Keep text readable.
- Do not expose passwords, tokens or secrets.
- Do not fabricate or edit command results.
- Do not run terraform apply for this lab.
- Store all images in this directory's images folder.

## Screenshot gallery

The following genuine lab captures are available with this lab. They are stored in the module's image/evidence folders.

### 03-terraform-configuration.png

![03-terraform-configuration.png](images/03-terraform-configuration.png)

### 04-terraform-init.png

![04-terraform-init.png](images/04-terraform-init.png)

### 05-provider-version.png

![05-provider-version.png](images/05-provider-version.png)

### 06-lock-file.png

![06-lock-file.png](images/06-lock-file.png)

### 07-terraform-validate.png

![07-terraform-validate.png](images/07-terraform-validate.png)

### 08-terraform-plan.png

![08-terraform-plan.png](images/08-terraform-plan.png)

### 09-resource-group-details.png

![09-resource-group-details.png](images/09-resource-group-details.png)

<!-- PMWI-DAY01-SCREENSHOTS:END -->

<!-- PMWI-DAY01-INLINE-IMAGES:START -->

## Lab screenshot evidence

The screenshots below are embedded from this lab's images directory and retained alongside the lab instructions.

### Additional lab screenshots

![terraform configuration](images/03-terraform-configuration.png)

![terraform init](images/04-terraform-init.png)

![provider version](images/05-provider-version.png)

![lock file](images/06-lock-file.png)

![terraform validate](images/07-terraform-validate.png)

![terraform plan](images/08-terraform-plan.png)

![resource group details](images/09-resource-group-details.png)

<!-- PMWI-DAY01-INLINE-IMAGES:END -->

