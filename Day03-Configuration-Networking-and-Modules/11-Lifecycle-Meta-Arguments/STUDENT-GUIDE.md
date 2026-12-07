# Student Guide — Module 11

## Before you begin

Use your assigned student resource group. Do not create a new resource group. Do not commit `terraform.tfvars`.

Copy the example variable file:

Bash:
```bash
cp terraform.tfvars.example terraform.tfvars
```

PowerShell:
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your subscription ID and assigned resource group.

## Bash

```bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/11-Lifecycle-Meta-Arguments
terraform version
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan
```

## PowerShell

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/11-Lifecycle-Meta-Arguments"
terraform version
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
terraform plan
```

## Exercise 1 — prevent_destroy

Inspect the lifecycle block on `azurerm_network_security_group.training`.

Explain:
1. What `prevent_destroy = true` is intended to prevent.
2. What happens if a change requires replacement.
3. Why removing the resource block also removes this protection.

Do not attempt to destroy or replace the Azure resource.

## Exercise 2 — ignore_changes

Inspect `ignore_changes = [tags["Owner"]]`.

Explain why an organization might allow another process to manage the Owner tag and what risks arise when Terraform ignores an attribute.

Do not change tags in Azure.

## Exercise 3 — create_before_destroy

Inspect `terraform_data.replacement_example`.

Explain how `create_before_destroy` changes replacement ordering and why naming collisions can make this strategy unsuitable for some resources.

Do not apply the Azure root module.

## Exercise 4 — replace_triggered_by

Use the isolated local-only configuration in `lifecycle-demo/`. It contains only
Terraform's built-in `terraform_data` resources; it has no Azure provider,
Azure resources, Azure credentials, or shared state.

1. Open `lifecycle-demo/README.md` and follow the Bash or PowerShell setup.
2. Run `terraform init` in `lifecycle-demo/`.
3. Run `terraform apply` in `lifecycle-demo/` to establish its own local demonstration state. This apply does not create Azure resources.
4. Change `deployment_revision` from `revision-1` to `revision-2` in `lifecycle-demo/terraform.tfvars`.
5. Run `terraform plan` in `lifecycle-demo/`.
6. Identify the planned replacement of `terraform_data.revision`.
7. Identify the replacement of `terraform_data.application`, triggered by the planned action on the revision resource.
8. Record the resource actions shown in the plan.

Expected result: Terraform plans to replace the revision resource and the application resource. `replace_triggered_by` responds to planned actions on the referenced managed resource; it does not compare arbitrary values itself.

Do not run this demonstration in the Azure root module. Never copy or reuse Azure root-module state. The local-only demonstration state must remain inside `lifecycle-demo/`.

## Exercise 5 — lifecycle review

For each lifecycle rule, record:
- The operational problem it addresses.
- The behavior it changes.
- One limitation or risk.
- Whether it is appropriate for a production Azure resource.

## Completion

Capture all evidence listed in `SCREENSHOTS.md` and submit the screenshots and lifecycle review to the instructor.

<!-- MODULE11-LIFECYCLE-REFINEMENT -->
## Additional Practical Exercises — Lifecycle Replacement

These exercises extend the lifecycle examples. The Azure root configuration remains plan-only. Use only the isolated `lifecycle-demo/` directory for local `terraform_data` apply demonstrations. Do not run `terraform apply` or `terraform destroy` against the Azure root module.

### Exercise B — `create_before_destroy`

1. In the isolated `lifecycle-demo/` directory, change `replacement_revision` from `revision-1` to `revision-2`.
2. Run `terraform plan` in `lifecycle-demo/`.
3. Find the planned replacement of `terraform_data.replacement_example`.
4. Inspect the action ordering and identify the create-before-destroy behavior.
5. Record the result.

Expected result: Terraform plans to create the replacement object before destroying the previous object. This ordering is useful where downtime must be reduced, but it can require temporary additional capacity and may not be possible when the remote platform requires unique names.

### Exercise C — `prevent_destroy`

1. Review the lifecycle block on `azurerm_network_security_group.training`.
2. Explain what happens if a proposed change requires Terraform to destroy and recreate that NSG while `prevent_destroy = true` remains in the configuration.
3. Do not apply the Azure configuration.

Expected result: Terraform rejects a plan that would destroy the protected resource while the lifecycle rule remains configured. This is a configuration-level safeguard, not a permanent deletion lock. Removing the resource block also removes the lifecycle rule from configuration.

### Exercise D — `ignore_changes`

1. Review `ignore_changes = [tags["Owner"]]` on the NSG.
2. Explain how Terraform treats an externally changed Owner tag.
3. Compare that with a change to another managed tag, such as `Environment`.
4. Do not apply the Azure configuration.

Expected result: Terraform ignores changes to the specified Owner tag during update planning, while other managed attributes remain subject to normal reconciliation.

### Safety and evidence

- Keep the Azure root module plan-only.
- Use a separate disposable directory and local state for any apply-based demonstration.
- Never copy or reuse a student's Azure state file for the disposable demonstration.
- Do not use a real Azure resource group for the `terraform_data` lifecycle demonstrations.
- Capture the relevant plan output and explain the action symbols and ordering.
