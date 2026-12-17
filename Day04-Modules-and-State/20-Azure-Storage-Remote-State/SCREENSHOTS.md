# Lab Screenshot Checklist

Capture genuine screenshots from the student environment.

| Number | Screenshot | Evidence | Complete |
|---|---|---|---|
| 01 | cloud-shell-environment.png | Working directory and environment | [ ] |
| 02 | terraform-version.png | Terraform 1.12.2 verification | [ ] |
| 03 | configuration-files.png | Relevant Terraform configuration | [ ] |
| 04 | terraform-init.png | Successful Terraform initialisation | [ ] |
| 05 | provider-version.png | Required provider version | [ ] |
| 06 | lock-file.png | Dependency lock file present | [ ] |
| 07 | terraform-validate.png | Successful configuration validation | [ ] |
| 08 | terraform-plan.png | Terraform plan results | [ ] |
| 09 | execution-result.png | Successful execution, where applicable | [ ] |
| 10 | azure-verification.png | Azure resource verification, where applicable | [ ] |
| 11 | cleanup.png | Successful cleanup, where applicable | [ ] |

## Screenshot storage

Save all screenshots in this lab's `images/` directory.

## Screenshot standards

- Use genuine screenshots from the student environment.
- Ensure commands and output are readable.
- Redact credentials, tokens and secrets.
- Include Bash and PowerShell evidence where applicable.
- Remove checklist items that are not relevant to this lab.
- Embed screenshots in the relevant sections of the lab instructions.

## Lab20 completion evidence

Capture these genuine screenshots during the relevant lab steps and save them in
the module's `evidence/` directory.

| Filename | Required evidence |
|---|---|
| `M20-04-remote-state-lineage.png` | `terraform state pull` verification showing the expected lineage and serial. |
| `M20-05-remote-state-resources.png` | `terraform state list` showing the expected managed resources. |
| `M20-06-terraform-plan.png` | `terraform plan -detailed-exitcode` reporting no changes. |

The first three proposed screenshots are intentionally omitted.