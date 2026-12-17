# Module 20 — Screenshot Evidence Checklist

Capture genuine screenshots during the corresponding lab steps. Save only Module 20 evidence in this module's `evidence/` directory. Do not copy screenshots from other modules into this directory.

| Step | Filename | Required evidence | Complete |
|---|---|---|---|
| 01 | `M20-01-working-directory.png` | Repository and Module 20 Terraform working directory | [ ] |
| 02 | `M20-02-terraform-version.png` | Terraform CLI 1.12.2 | [ ] |
| 03 | `M20-03-azure-identity.png` | Active `Terraform` subscription and student identity; redact personal identifiers as required | [ ] |
| 04 | `M20-04-remote-state-lineage.png` | Remote state lineage and serial from the verified state | [ ] |
| 05 | `M20-05-remote-state-resources.png` | `terraform state list` showing the expected resource addresses | [ ] |
| 06 | `M20-06-terraform-plan.png` | `terraform plan -detailed-exitcode` showing no changes | [ ] |
| 07 | `M20-07-private-state-container.png` | Azure Portal or CLI evidence that the state container is private | [ ] |
| 08 | `M20-08-storage-rbac.png` | Required Blob data-plane role assignment | [ ] |
| 09 | `M20-09-blob-versioning.png` | Blob versioning configuration, where enabled by the classroom setup | [ ] |
| 10 | `M20-10-backend-configuration.png` | Backend configuration with tenant/account/key values redacted | [ ] |
| 11 | `M20-11-provider-lock-file.png` | AzureRM 4.74.0 selected in `.terraform.lock.hcl` | [ ] |
| 12 | `M20-12-terraform-init.png` | Successful backend initialisation | [ ] |
| 13 | `M20-13-state-pull-verification.png` | Successful remote state pull; show metadata only, not full state contents | [ ] |

## Capture requirements

- Capture screenshots at the relevant lab step, not as a fabricated reconstruction.
- Use readable terminal or portal output.
- Redact tenant IDs, subscription IDs, personal identifiers, storage account names, state keys and any credentials where classroom policy requires.
- Never capture access keys, SAS tokens, passwords, private keys or full Terraform state contents.
- Do not capture or publish `.tfstate`, `.tfplan`, `.tfvars` or backup files.
- If a step is not performed in a student's environment, leave it unchecked and explain why; do not reuse another student's evidence.
- Keep Bash and PowerShell evidence separate where both shells are part of the exercise.
