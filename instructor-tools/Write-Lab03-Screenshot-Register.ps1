$ErrorActionPreference = "Stop"

$registerPath = Join-Path $PSScriptRoot "SCREENSHOTS.md"
$backupPath = Join-Path $PSScriptRoot "SCREENSHOTS.md.pre-lab03-update"

if ((Test-Path $registerPath) -and -not (Test-Path $backupPath)) {
    Copy-Item -Path $registerPath -Destination $backupPath
    Write-Host "Existing screenshot register backed up to SCREENSHOTS.md.pre-lab03-update"
}

$register = @'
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
| 01 | `01-bash-terraform-working-directory.png` | Lab03 Terraform working directory | [ ] |
| 02 | `02-bash-terraform-version.png` | Terraform CLI 1.12.2 | [ ] |
| 03 | `03-bash-terraform-directory-contents.png` | Terraform configuration directory contents | [ ] |
| 04 | `04-bash-version-constraints.png` | Terraform and AzureRM version constraints | [ ] |
| 05 | `05-bash-azurerm-provider-configuration.png` | AzureRM provider configuration | [ ] |
| 06 | `06-bash-variable-definitions.png` | Input variable definitions and validation | [ ] |
| 07 | `07-bash-example-variable-values.png` | Example variable values | [ ] |
| 08 | `08-bash-student-variable-values.png` | Student-specific variable values | [ ] |
| 09 | `09-bash-main-terraform-configuration.png` | Data sources and output definitions | [ ] |
| 10 | `10-bash-terraform-version-constraints.png` | Terraform version configuration | [ ] |
| 11 | `11-bash-provider-lock-file.png` | AzureRM provider lock file, version 4.74.0 | [ ] |
| 12 | `12-bash-terraform-init.png` | Successful Terraform initialization | [ ] |
| 13 | `13-bash-terraform-format-check.png` | Terraform formatting check | [ ] |
| 14 | `14-bash-terraform-validation.png` | Successful Terraform validation | [ ] |
| 15 | `15-bash-no-existing-terraform-state.png` | Initial Terraform state inspection | [ ] |
| 16 | `16-bash-terraform-directory-state-check.png` | Terraform working directory and state-file check | [ ] |
| 17 | `17-bash-azure-subscription-verification.png` | Authenticated Azure subscription verification | [ ] |
| 18 | `18-bash-student-resource-group-verification.png` | Assigned student resource group verification | [ ] |
| 19 | `19-bash-terraform-plan-output.png` | Read-only plan and six output values | [ ] |
| 20 | `20-bash-command-line-variable-override.png` | Command-line variable override | [ ] |
| 21 | `21-bash-environment-variable-precedence.png` | TF_VAR environment variable and precedence | [ ] |
| 22 | `22-bash-command-line-variable-override.png` | Command-line override takes precedence | [ ] |
| 23 | `23-bash-invalid-environment-validation.png` | Invalid environment value rejected | [ ] |
| 24 | `24-bash-invalid-resource-group-validation.png` | Invalid resource group name rejected | [ ] |
| 25 | `25-bash-invalid-student-number-validation.png` | Invalid student number rejected | [ ] |
| 26 | `26-bash-clear-environment-variable.png` | TF_VAR environment variable cleanup, if captured | [ ] |
| 27 | `27-bash-default-variable-values.png` | Plan using restored/default variable values | [ ] |
| 28 | `28-bash-no-terraform-state-confirmation.png` | Confirmation that no valid Terraform state exists | [ ] |

## PowerShell screenshots

| No. | Filename | Evidence | Complete |
|---:|---|---|:---:|
| 01 | `01-powershell-terraform-working-directory.png` | Lab03 Terraform working directory | [ ] |
| 02 | `02-powershell-terraform-version.png` | Terraform CLI 1.12.2 | [ ] |
| 03 | `03-powershell-terraform-directory-contents.png` | Terraform configuration directory contents | [ ] |
| 04 | `04-powershell-version-constraints.png` | Terraform and AzureRM version constraints | [ ] |
| 05 | `05-powershell-azurerm-provider-configuration.png` | AzureRM provider configuration | [ ] |
| 06 | `06-powershell-variable-definitions.png` | Input variable definitions and validation | [ ] |
| 07 | `07-powershell-example-variable-values.png` | Example variable values | [ ] |
| 08 | `08-powershell-student-variable-values.png` | Student-specific variable values | [ ] |
| 09 | `09-powershell-main-terraform-configuration.png` | Data sources and output definitions | [ ] |
| 10 | `10-powershell-provider-lock-file.png` | AzureRM provider lock file, version 4.74.0 | [ ] |
| 11 | `11-powershell-terraform-init.png` | Successful Terraform initialization | [ ] |
| 12 | `12-powershell-terraform-format-check.png` | Terraform formatting check | [ ] |
| 13 | `13-powershell-terraform-validation.png` | Successful Terraform validation | [ ] |
| 14 | `14-powershell-no-existing-terraform-state.png` | Initial Terraform state inspection | [ ] |
| 15 | `15-powershell-terraform-directory-state-check.png` | Terraform working directory and state-file check | [ ] |
| 16 | `16-powershell-azure-subscription-verification.png` | Authenticated Azure subscription verification | [ ] |
| 17 | `17-powershell-student-resource-group-verification.png` | Assigned student resource group verification | [ ] |
| 18 | `18-powershell-terraform-plan-output.png` | Read-only plan and six output values | [ ] |
| 19 | `19-powershell-command-line-variable-override.png` | Command-line variable override | [ ] |
| 20 | `20-powershell-environment-variable-precedence.png` | TF_VAR environment variable and precedence | [ ] |
| 21 | `21-powershell-command-line-variable-override.png` | Command-line override takes precedence | [ ] |
| 22 | `22-powershell-invalid-environment-validation.png` | Invalid environment value rejected, if captured | [ ] |
| 23 | `23-powershell-invalid-resource-group-validation.png` | Invalid resource group name rejected, if captured | [ ] |
| 24 | `24-powershell-invalid-student-number-validation.png` | Invalid student number rejected, if captured | [ ] |
| 25 | `25-powershell-clear-environment-variable.png` | TF_VAR environment variable cleanup, if captured | [ ] |
| 26 | `26-powershell-default-variable-values.png` | Plan using restored/default variable values | [ ] |
| 27 | `27-powershell-empty-state-file-check.png` | Zero-byte state file and invalid state inspection | [ ] |
| 28 | `28-powershell-final-verification.png` | Final Terraform version and validation checks | [ ] |

## Completion summary

- [ ] Bash screenshots copied into `images/`.
- [ ] PowerShell screenshots copied into `images/`.
- [ ] Each screenshot checked for readability.
- [ ] Sensitive information redacted.
- [ ] Register updated to reflect the screenshots actually present.

**Important:** A screenshot must not be marked complete merely because it was captured. It must first be copied into the repository's `images/` directory and checked.
'@

Set-Content -Path $registerPath -Value $register -Encoding utf8

Write-Host ""
Write-Host "Lab03 screenshot register created:"
Write-Host $registerPath
Write-Host ""
Write-Host "Line count:"
(Get-Content -Path $registerPath).Count
Write-Host ""
Write-Host "Bash screenshot entries:"
(Select-String -Path $registerPath -Pattern '^\| \d{2} \| `\d{2}-bash-' ).Count
Write-Host ""
Write-Host "PowerShell screenshot entries:"
(Select-String -Path $registerPath -Pattern '^\| \d{2} \| `\d{2}-powershell-' ).Count
Write-Host ""
Write-Host "Beginning of register:"
Get-Content -Path $registerPath -TotalCount 12
Write-Host ""
Write-Host "End of register:"
Get-Content -Path $registerPath -Tail 10
