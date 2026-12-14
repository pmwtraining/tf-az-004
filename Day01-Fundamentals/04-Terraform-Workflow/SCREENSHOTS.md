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
