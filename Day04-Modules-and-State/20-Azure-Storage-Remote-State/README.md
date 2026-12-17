# 20 Azure Storage Remote State

> Scaffold only – instructor authoring and validation required.

## Objectives
To be completed.

## Prerequisites
To be completed.

## Bash instructions
See `bash/`. Provide complete, independently tested Bash steps.

## PowerShell instructions
See `powershell/`. Provide complete, independently tested PowerShell steps.

## Terraform
See `terraform/`. Pin Terraform 1.12.2 and AzureRM 4.74.0. Commit `.terraform.lock.hcl`.

## Expected results, validation, troubleshooting and cleanup
To be completed.
## Lab20 completion and validation

The Azure Blob remote-state backend was initialised successfully using the existing
backend configuration and Entra ID authentication.

The original local state was restored to the remote Blob and verified byte-for-byte
against the preserved original backup. The original backup and the preserved
pre-recovery remote-state copy remain intact.

Remote state verification confirmed:

- Lineage: `a8437fcf-0445-3881-f8bd-1d67479c34d0`
- Serial: `2`
- Expected managed resources were present in the remote state inventory.
- `terraform plan -detailed-exitcode` reported: **No changes. Your infrastructure
  matches the configuration.**

No `terraform apply`, `terraform destroy`, or `terraform force-unlock` was used
during final verification. The infrastructure was not changed.

### Required completion evidence

Capture the following genuine screenshots during the corresponding verification
steps and store them in this module's `evidence/` directory:

- `M20-04-remote-state-lineage.png` — remote state lineage and serial.
- `M20-05-remote-state-resources.png` — output of `terraform state list`.
- `M20-06-terraform-plan.png` — successful plan showing no changes.

The first three proposed screenshots are intentionally omitted from this
completion evidence set.