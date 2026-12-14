# Instructor Guide — Module 11

## Technical baseline

- Terraform CLI: exactly 1.12.2.
- AzureRM provider: exactly 4.74.0.
- Azure region: `norwayeast`.
- Local state only.
- No remote backend.
- Existing student resource group is read through `data.azurerm_resource_group.student`.

## Safety and teaching notes

The root module contains Azure resources for plan review. Students must not apply or destroy this root module as part of the core exercise.

`prevent_destroy` and `ignore_changes` are attached to the example network security group:
- `prevent_destroy` rejects a plan that would destroy the protected resource while its configuration remains.
- Removing the resource configuration also removes the lifecycle protection.
- `ignore_changes` suppresses differences for the selected attribute during normal updates; discuss the governance risks of ignoring unmanaged drift.

`terraform_data` is used for local lifecycle demonstrations:
- `replace_triggered_by` links the application example to the revision example.
- `create_before_destroy` is shown on a `terraform_data` resource.
- A meaningful replacement sequence generally requires prior state. If an apply demonstration is desired, use a disposable copy containing only the `terraform_data` examples and obtain instructor approval first. Never apply the Azure root module for this purpose.

## Instructor validation

1. Confirm `required_version = "= 1.12.2"`.
2. Confirm AzureRM source and version are `hashicorp/azurerm` and `= 4.74.0`.
3. Confirm `.terraform.lock.hcl` is generated and committed.
4. Confirm no backend block exists.
5. Confirm the student resource group is read using a data source.
6. Confirm no resource group resource is declared.
7. Confirm the four lifecycle meta-arguments are represented.
8. Run `terraform fmt -check -recursive`.
9. Run `terraform init -backend=false -lockfile=readonly`.
10. Run `terraform validate`.
11. Review `terraform plan`; do not apply or destroy.
12. Check all required student evidence files.

## Screenshot evidence

Expected student evidence is defined in the module's `SCREENSHOTS.md`. Verify filenames, authenticity, relevance, and that no credentials are visible.

<!-- MODULE11-INSTRUCTOR-REFINEMENT -->
## Instructor Notes — Lifecycle Replacement Demonstrations

### Demonstration design

The `terraform_data` examples are deliberately separated from the Azure resources. They allow lifecycle planning concepts to be demonstrated without provisioning Azure infrastructure.

`terraform_data.revision` uses `triggers_replace = var.deployment_revision`. Changing the variable produces a replacement action for the revision resource. `terraform_data.application` references that resource through `replace_triggered_by`, so a planned action on the revision resource triggers replacement of the application resource.

`terraform_data.replacement_example` uses `triggers_replace = var.replacement_revision`. Changing that variable produces a replacement action. Its `create_before_destroy` lifecycle rule instructs Terraform to create the replacement object before destroying the old object.

### Expected plan interpretation

| Demonstration | Input change | Expected plan behavior |
| --- | --- | --- |
| `replace_triggered_by` | `deployment_revision`: revision-1 to revision-2 | Replace `terraform_data.revision`; replace `terraform_data.application` |
| `create_before_destroy` | `replacement_revision`: revision-1 to revision-2 | Replace `terraform_data.replacement_example`, with create-before-destroy ordering |
| `prevent_destroy` | A proposed change requiring NSG destruction | Plan is rejected while the resource and lifecycle rule remain configured |
| `ignore_changes` | External change to the Owner tag | Owner tag difference is ignored during update planning |

### Teaching cautions

- `prevent_destroy` only protects a resource while its resource block and lifecycle rule remain in the configuration. It is not a permanent Azure deletion lock.
- `ignore_changes` applies only to the specified attribute path. Other attributes continue to be managed normally.
- `create_before_destroy` can require temporary additional capacity and can fail where the remote platform enforces unique names or other constraints.
- `replace_triggered_by` reacts to planned actions on referenced managed resources. It is not a general-purpose expression comparison.
- Do not ask students to apply or destroy the Azure root module.
- If an apply-based demonstration is desired, prepare and inspect a separate disposable copy containing only the local `terraform_data` examples and local state. Keep that demonstration isolated from Azure credentials and student state.

### Instructor validation expectations

1. Confirm Terraform CLI is exactly 1.12.2.
2. Confirm AzureRM provider is pinned to 4.74.0 and the lock file selects that version.
3. Run `terraform fmt -check -recursive`.
4. Run `terraform init -backend=false -lockfile=readonly`.
5. Run `terraform validate`.
6. Review the Azure root module plan only when specifically authorized; do not apply or destroy.
7. Confirm that student instructions distinguish the Azure plan-only exercise from any isolated local demonstration.

## Isolated student demonstration directory

The student-facing `lifecycle-demo/` directory is a standalone local-only Terraform
configuration. It contains only `terraform_data` resources and a Terraform version
constraint. It must not contain an Azure provider, Azure resources, Azure credentials,
or copied state. Students may run `terraform apply` only in this directory to
establish local demonstration state, then use `terraform plan` to inspect replacement
behavior. The Azure root module remains plan-only.
