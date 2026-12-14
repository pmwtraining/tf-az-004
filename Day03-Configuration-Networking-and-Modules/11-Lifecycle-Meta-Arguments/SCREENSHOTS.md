# Module 11 — Screenshot Evidence Checklist

**Course:** PMWI Terraform Associate 004 — Azure<br>
**Terraform CLI:** 1.12.2<br>
**AzureRM provider:** 4.74.0

Save genuine screenshots in the `evidence/` directory using the exact filenames below.

## Required Evidence

| ID | Filename | Evidence required |
|---|---|---|
| 01 | `M11-01-terraform-version.png` | Terraform CLI reports version 1.12.2 |
| 02 | `M11-02-module-file-structure.png` | Module directory and key files |
| 03 | `M11-03-lifecycle-configuration.png` | Lifecycle configuration |
| 04 | `M11-04-terraform-format.png` | Successful Terraform formatting check |
| 05 | `M11-05-terraform-init.png` | Successful initialisation and selected provider |
| 06 | `M11-06-terraform-validate.png` | Successful Terraform validation |
| 07 | `M11-07-prevent-destroy.png` | `prevent_destroy` example |
| 08 | `M11-08-ignore-changes.png` | `ignore_changes` example |
| 09 | `M11-09-lifecycle-examples.png` | Lifecycle examples |
| 10 | `M11-10-lifecycle-demo-configuration.png` | Isolated lifecycle demonstration configuration |
| 13 | `M11-13-replace-triggered-by-plan.png` | Isolated plan demonstrating `replace_triggered_by` |
| 14 | `M11-14-create-before-destroy-plan.png` | Isolated plan demonstrating `create_before_destroy` |

**Total required screenshots: 12**

## Evidence Rules

- Screenshots must come from the student's own environment.
- Keep the relevant command, configuration and output visible.
- Do not fabricate, edit or substitute screenshots.
- Do not expose passwords, access tokens, client secrets or credentials.
- Do not capture secrets from `terraform.tfvars`.
- Do not run Azure root-module apply or destroy operations to obtain evidence.
- M11-13 and M11-14 must use the isolated `lifecycle-demo/` configuration and its local demonstration state.

## Exercise-to-Evidence Mapping

- M11-01 to M11-06: Environment, configuration and Terraform validation.
- M11-07 and M11-08: Lifecycle protection and change-management examples.
- M11-09 and M11-10: Lifecycle configuration and isolated demonstration.
- M11-13: `replace_triggered_by` plan.
- M11-14: `create_before_destroy` plan.

## Final Evidence Check

Before release:

1. Confirm all 12 required PNG files exist in `evidence/`.
2. Confirm every file has a non-zero size.
3. Confirm filenames match this checklist exactly.
4. Confirm no additional or obsolete screenshots are treated as required evidence.
5. Confirm the README and student guide agree with this checklist.
