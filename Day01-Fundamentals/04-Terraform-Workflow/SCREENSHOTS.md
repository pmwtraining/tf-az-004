# Lab 04 — Screenshot Evidence Checklist

Capture genuine evidence from your own student environment. Store images in this module's existing `images/` directory. Do not overwrite existing images unless you have verified the new capture is better. Redact credentials, tokens and sensitive values.

> **PROTECTED RESOURCE:** Every screenshot and final check must make clear that Terraform address **`azurerm_storage_account.lab04`** and the Azure Storage Account named by **`terraform output -raw storage_account_name`** are retained. The account contains the cloned course repository. Do not capture or perform a deletion exercise.

## Bash evidence

| ID | Suggested filename | Evidence required | Status |
|---|---|---|---|
| B01 | `bash-01-environment.png` | Working directory, Terraform 1.12.2, signed-in identity and Terraform subscription | [ ] |
| B02 | `bash-02-resource-group.png` | Existing assigned student resource group and location | [ ] |
| B03 | `bash-03-configuration-review.png` | Terraform resource group data source and `azurerm_storage_account.lab04` resource | [ ] |
| B04 | `bash-04-provider-lock.png` | `terraform providers` and lock file showing AzureRM 4.74.0 | [ ] |
| B05 | `bash-05-init-validation.png` | Successful init, fmt check and validate | [ ] |
| B06 | `bash-06-create-plan.png` | Saved plan showing only the intended Storage Account creation | [ ] |
| B07 | `bash-07-deployed-resource.png` | Successful apply and Azure Storage Account name/verification | [ ] |
| B08 | `bash-08-state-outputs.png` | `terraform state list`, state show and outputs; resource address visible | [ ] |
| B09 | `bash-09-grs-plan.png` | Reviewed in-place LRS-to-GRS plan | [ ] |
| B10 | `bash-10-grs-verification.png` | Azure reports GRS for the same Storage Account name | [ ] |
| B11 | `bash-11-lrs-restoration.png` | Reviewed LRS restoration plan and Azure reports LRS for the same account | [ ] |
| B12 | `bash-12-final-state-and-plan.png` | Final normal plan and state showing `azurerm_storage_account.lab04` retained | [ ] |
| B13 | `bash-13-storage-account-retained.png` | Azure confirms the named Storage Account still exists in the assigned resource group | [ ] |
| B14 | `bash-14-protection-locks.png` | Instructor/student evidence of `PMWI-Protect-ResourceGroup` and `PMWI-Protect-StorageAccount` in applicable scopes | [ ] |

## PowerShell evidence

| ID | Suggested filename | Evidence required | Status |
|---|---|---|---|
| P01 | `powershell-01-environment.png` | Working directory, Terraform 1.12.2, signed-in identity and Terraform subscription | [ ] |
| P02 | `powershell-02-resource-group.png` | Existing assigned student resource group and location | [ ] |
| P03 | `powershell-03-configuration-review.png` | Terraform resource group data source and `azurerm_storage_account.lab04` resource | [ ] |
| P04 | `powershell-04-provider-lock.png` | `terraform providers` and lock file showing AzureRM 4.74.0 | [ ] |
| P05 | `powershell-05-init-validation.png` | Successful init, fmt check and validate | [ ] |
| P06 | `powershell-06-create-plan.png` | Saved plan showing only the intended Storage Account creation | [ ] |
| P07 | `powershell-07-deployed-resource.png` | Successful apply and Azure Storage Account name/verification | [ ] |
| P08 | `powershell-08-state-outputs.png` | `terraform state list`, state show and outputs; resource address visible | [ ] |
| P09 | `powershell-09-grs-plan.png` | Reviewed in-place LRS-to-GRS plan | [ ] |
| P10 | `powershell-10-grs-verification.png` | Azure reports GRS for the same Storage Account name | [ ] |
| P11 | `powershell-11-lrs-restoration.png` | Reviewed LRS restoration plan and Azure reports LRS for the same account | [ ] |
| P12 | `powershell-12-final-state-and-plan.png` | Final normal plan and state showing `azurerm_storage_account.lab04` retained | [ ] |
| P13 | `powershell-13-storage-account-retained.png` | Azure confirms the named Storage Account still exists in the assigned resource group | [ ] |
| P14 | `powershell-14-protection-locks.png` | Instructor/student evidence of `PMWI-Protect-ResourceGroup` and `PMWI-Protect-StorageAccount` in applicable scopes | [ ] |

## Capture standards

- Keep the command and its result visible in the same capture where practical.
- Use the correct Bash or PowerShell filename prefix.
- Capture plan review separately from successful apply.
- A displayed plan alone does not prove that apply succeeded.
- In final evidence, show the exact Terraform resource address and the physical Azure Storage Account name.
- Do not capture private keys, access keys, tokens, passwords or connection strings.
- Never capture or commit Terraform state files or saved plan files.
- Do not mark evidence complete until the actual image exists and has been checked.
- **There must be no destroy-plan, destroy-apply or lock-removal evidence for this lab.**

## Instructor review

- [ ] Correct Terraform and AzureRM versions confirmed.
- [ ] Correct student subscription and resource group confirmed.
- [ ] Initial plan targets only the Lab04 Storage Account.
- [ ] Replication updates are in-place and verified in Azure.
- [ ] Final normal plan reviewed; no unintended changes.
- [ ] Terraform state still contains `azurerm_storage_account.lab04`.
- [ ] Physical Azure Storage Account name matches Terraform output.
- [ ] Storage Account still exists in the assigned resource group.
- [ ] `PMWI-Protect-ResourceGroup` remains in place.
- [ ] `PMWI-Protect-StorageAccount` remains in place, where assigned.
- [ ] No deletion, replacement or unlock operation performed.
