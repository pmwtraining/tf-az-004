# Module 11 — Lifecycle Meta-Arguments

**Course:** PMWI Terraform Associate 004 — Azure<br>
**Terraform CLI:** 1.12.2<br>
**AzureRM provider:** 4.74.0<br>
**Default region:** `norwayeast`<br>
**State:** Local

## Purpose

Explore `prevent_destroy`, `ignore_changes`, `create_before_destroy`, and `replace_triggered_by`.

## Safety

The Azure configuration references the pre-provisioned student resource group through a data source. It does not create or delete a resource group.

Do not run `terraform apply` or `terraform destroy` against this Azure root module as part of the core student exercise. Review plans only. The `terraform_data` examples are local Terraform demonstrations. Any apply-based state exercise must use a disposable copy and instructor supervision.

`prevent_destroy` only protects a resource while its resource configuration remains present. Removing the resource block also removes that protection.

## Setup

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set your subscription ID and assigned student resource group.
3. Authenticate to Azure using the approved classroom method.
4. Follow `STUDENT-GUIDE.md`.

Do not commit `terraform.tfvars`, state files, plan files, credentials, or `.terraform/`.

## Evidence

Screenshots are stored in the `evidence/` directory.

The required evidence set contains 12 screenshots:

| Screenshot | Evidence |
|---|---|
| M11-01-terraform-version.png | Terraform CLI version |
| M11-02-module-file-structure.png | Module file structure |
| M11-03-lifecycle-configuration.png | Lifecycle configuration |
| M11-04-terraform-format.png | Terraform formatting |
| M11-05-terraform-init.png | Terraform initialisation |
| M11-06-terraform-validate.png | Terraform validation |
| M11-07-prevent-destroy.png | prevent_destroy example |
| M11-08-ignore-changes.png | ignore_changes example |
| M11-09-lifecycle-examples.png | Lifecycle examples |
| M11-10-lifecycle-demo-configuration.png | Lifecycle demonstration configuration |
| M11-13-replace-triggered-by-plan.png | replace_triggered_by plan |
| M11-14-create-before-destroy-plan.png | create_before_destroy plan |

## Validation and Release

Before committing:

- Verify Terraform CLI 1.12.2.
- Verify AzureRM provider 4.74.0.
- Run Terraform formatting and validation checks.
- Confirm all 12 evidence screenshots are present.
- Run the repository lab validation script.
- Run git diff --check.
- Ensure no credentials, state files, plan files or .terraform directories are committed.

Do not run terraform apply or terraform destroy against the Azure root module as part of the core student exercise.
