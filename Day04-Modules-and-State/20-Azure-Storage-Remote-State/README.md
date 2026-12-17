# 20 — Azure Storage Remote State

**Course:** PMWI Terraform Associate 004 — Azure
**Terraform CLI:** 1.12.2
**AzureRM provider:** 4.74.0
**Azure region:** `norwayeast`
**Initial state:** Local
**Target backend:** Azure Blob Storage using Microsoft Entra ID authentication

## Purpose

Configure and use an Azure Blob Storage backend for Terraform state. The lab demonstrates why state must be stored securely, how a backend is configured, how local state is migrated, and how to verify that Terraform is using the intended remote state.

The lab uses the pre-provisioned student storage account and resource group. It does not create a storage account or resource group.

## Learning objectives

By the end of this lab, delegates can:

- Explain the purpose and sensitivity of Terraform state.
- Identify the difference between local and remote state.
- Explain the Azure Blob backend and state locking.
- Configure the `azurerm` backend to use Azure CLI and Microsoft Entra ID authentication.
- Explain the storage permissions required to read and write the state blob.
- Initialise a backend and understand the local-to-remote migration prompt.
- Verify remote state lineage, serial number and managed-resource inventory.
- Run a plan to check that configuration and state agree.

## Prerequisites

- Completed the earlier Terraform workflow and Azure storage labs.
- Terraform CLI **1.12.2**.
- AzureRM provider **4.74.0**.
- Azure CLI authenticated as the assigned student identity.
- Access to the classroom subscription named `Terraform`.
- A pre-provisioned student resource group and storage account.
- A private Blob container reserved for Terraform state.
- Required data-plane permissions on the state container, normally **Storage Blob Data Contributor**, assigned in accordance with classroom policy.

Do not use storage account keys, SAS tokens, access keys, or credentials embedded in Terraform configuration.

## Architecture and security

The backend stores the state blob in an Azure Storage container. Authentication uses the signed-in Azure CLI identity and Microsoft Entra ID.

The backend configuration is separate from ordinary Terraform input variables. Terraform does not allow normal input variables or expressions inside a backend block. Each student must therefore supply their own backend settings when preparing their local `backend.tf`.

Keep the container private. Grant only the access required by the student identity. Do not expose state blobs publicly: state can contain sensitive infrastructure metadata and, depending on the configuration, secret values.

## Lab workflow

1. Confirm the repository working directory and Terraform CLI version.
2. Confirm the active Azure subscription and signed-in identity.
3. Confirm the assigned student resource group, storage account and private state container.
4. Review the local-state configuration and preserve a backup before migration.
5. Review `backend.tf.example`; create a student-specific `backend.tf` locally using the assigned values.
6. Confirm the backend uses Azure CLI and Microsoft Entra ID authentication.
7. Run `terraform init` from this module's `terraform/` directory. Review any migration prompt carefully. Do not proceed if the source state, destination, identity or target container is unexpected.
8. Verify the backend by pulling and inspecting state metadata and listing managed resources.
9. Run `terraform plan` and confirm whether the configuration matches the state.
10. Capture the required screenshots at the relevant steps.

Do not copy another student's backend settings or state key. Do not run `terraform init -upgrade` for this lab.

## Backend configuration example

See `terraform/backend.tf.example`. It is a template only. Replace its clearly marked placeholders with the values assigned to the student before copying it to `backend.tf`.

The example must not be renamed to `backend.tf` unchanged. The actual student-specific `backend.tf` is local-only and must never be committed.

## Expected results

- Terraform reports version 1.12.2.
- The selected AzureRM provider is 4.74.0 and is recorded in `.terraform.lock.hcl`.
- The signed-in student identity has the required access to the private state container.
- Terraform initialises the Azure Blob backend successfully.
- `terraform state pull` returns state metadata from the intended remote backend.
- The lineage, serial and resource inventory are consistent with the expected state.
- A plan reports no changes when the configuration and state are aligned.

## Validation and safe handling

Run Terraform commands from this module's `terraform/` directory.

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/20-Azure-Storage-Remote-State/terraform"
terraform version
az account show --output table
terraform state pull
terraform state list
terraform plan -detailed-exitcode
```

A `terraform plan -detailed-exitcode` result of `0` means no changes are proposed. A result of `2` means changes are proposed and must be reviewed; it is not a successful no-change result.

Never paste the complete state output into public channels or commit it. Inspect only the metadata and resource addresses needed for verification, and redact account identifiers where required by classroom policy.

## Troubleshooting

- **Authentication failure:** confirm `az account show` identifies the assigned student identity and correct subscription. Re-authenticate using the approved classroom process.
- **Authorization failure:** check the data-plane role assignment on the state container. Subscription-level Contributor alone does not necessarily grant Blob data access.
- **Container not found:** verify the storage account, container name and resource group with the instructor. Do not create a replacement container without approval.
- **Backend initialisation error:** confirm the backend block is valid and the command is run from the correct Terraform directory.
- **Unexpected migration prompt or state lineage:** stop. Preserve both local and remote state copies and ask the instructor to investigate. Do not overwrite either state.
- **Unexpected plan:** do not apply. Review the configuration, workspace, backend and state inventory with the instructor.

## Cleanup boundary

This lab is focused on backend configuration and state management. Do not delete the storage account, state container or state blob as part of routine cleanup. Do not run `terraform destroy` against the backend or the classroom storage account.

Keep local state backups and recovery copies outside the Git repository, with access restricted according to classroom policy.

## Instructor validation record

The instructor's recorded completion run used Azure Blob remote state with Azure CLI and Microsoft Entra ID authentication. The original local state was restored to the intended remote blob and verified against the preserved original backup. Remote state lineage and serial were checked, the expected managed resources were present, and `terraform plan -detailed-exitcode` reported no changes.

No `terraform apply`, `terraform destroy` or `terraform force-unlock` was used during that final verification. This record documents the instructor's environment; students must capture their own evidence during their lab run.
