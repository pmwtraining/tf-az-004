# 09 Multiple VMs with Variables and `for_each`

## Lab purpose

Use a map of objects and `for_each` to define and manage three Linux virtual machines from one reusable Terraform configuration. The exercise demonstrates how stable map keys produce predictable resource addresses.

## Learning objectives

By the end of this lab, students should be able to:

1. Define a complex input variable using `map(object(...))`.
2. Use `for_each` to create multiple instances of the same resource type.
3. Reference related resources using matching map keys.
4. Use `each.key` and `each.value` in resource configuration.
5. Use `for` expressions to construct map outputs.
6. Explain implicit dependencies created by resource references.
7. Inspect a plan and identify the resources Terraform proposes to create or change.

## Certification alignment — Terraform Associate 004

| Objective | Coverage | Evidence |
|---|---|---|
| 2a — Install and version providers | Covered | Terraform and AzureRM version constraints and lock file |
| 2b — Provider role | Covered | AzureRM provider configuration |
| 2d — State | Partial | Local state and resource addresses; no remote backend exercise |
| 3a — Core workflow | Covered | init, fmt, validate, plan, apply discussion, destroy |
| 3b — init | Covered | Provider initialization |
| 3c — validate | Covered | Configuration validation |
| 3d — plan | Covered | Review three-instance plan |
| 3e — apply | Practical execution, subject to instructor authorization | Create resources only when approved |
| 3f — destroy | Covered | Controlled cleanup procedure |
| 3g — fmt | Covered | Formatting check |
| 4a — Resource and data blocks | Covered | Resource blocks and existing resource group data source |
| 4b — Resource references | Covered | VNet, subnet, NIC, IP and VM references |
| 4c — Variables and outputs | Covered | Inputs and map outputs |
| 4d — Complex types | Covered | `map(object(...))` |
| 4e — Expressions and functions | Covered | `for_each`, `each.key`, `each.value`, `for` expressions, validation |
| 4f — Resource dependencies | Covered | Implicit dependencies from references |
| 4g — Custom conditions | Partial | Input variable validation only |
| 4h — Sensitive data | Partial | Sensitive SSH public-key input; no Vault integration |
| 6a — Local backend | Covered | Local state |
| 7b — CLI state inspection | Covered | Suggested `terraform state list` and `terraform state show` |

This lab does not claim coverage of Vault integration, ephemeral values, write-only arguments, lifecycle meta-arguments, preconditions/postconditions, HCP Terraform, or remote state.

## Prerequisites

- Access to the PMWI Terraform training subscription.
- Existing student resource group, for example `rg-tf004-student01`.
- Terraform CLI exactly 1.12.2.
- AzureRM provider exactly 4.74.0.
- Azure Cloud Shell access and an authenticated Azure CLI session.
- An SSH key pair. Supply the public key only.
- A workstation public IPv4 address in CIDR notation, preferably `/32`.
- Sufficient UK South regional vCPU quota for the three selected VM sizes.

The lab uses the existing student resource group. It does not create, modify, or delete that resource group.

## Architecture

Three Linux VMs — `web`, `app`, and `database` — share one virtual network, subnet, and network security group. Each VM has its own public IP address and network interface. SSH ingress is restricted to the configured workstation CIDR.

The default example uses three `Standard_D2s_v5` VMs. This may require at least six regional vCPUs and can incur charges. Check quota and pricing before deployment. The instructor may reduce the VM sizes in `terraform.tfvars` where supported.

## Student tasks

1. Verify the working directory and Terraform CLI version.
2. Review `versions.tf`, `provider.tf`, `variables.tf`, `main.tf`, and `outputs.tf`.
3. Create `terraform.tfvars` from `terraform.tfvars.example`; enter the subscription ID, existing student resource group, SSH public key, and workstation CIDR.
4. Run `terraform init`, `terraform fmt -check`, and `terraform validate`.
5. Inspect `.terraform.lock.hcl` and confirm AzureRM 4.74.0.
6. Run `terraform plan` and identify the three VM instances and their supporting resources.
7. Inspect the resource addresses. The expected VM addresses are:
   - `azurerm_linux_virtual_machine.vm["web"]`
   - `azurerm_linux_virtual_machine.vm["app"]`
   - `azurerm_linux_virtual_machine.vm["database"]`
8. Explain how the keys in `var.vms` connect public IPs, NICs, associations, and VMs.
9. Only after instructor authorization, apply the plan and verify the outputs.
10. Complete the cleanup procedure after the exercise.

## Expected results

The plan should include one virtual network, one subnet, one network security group, three public IPs, three NICs, three NSG associations, and three Linux VMs, plus the existing resource group data lookup. No resource group should be created or destroyed.

The exact plan may vary if the instructor changes the VM sizes or configuration.

## Validation and troubleshooting

- `terraform version` must report Terraform v1.12.2.
- `terraform providers` and `.terraform.lock.hcl` should show AzureRM 4.74.0.
- `terraform fmt -check` should report no formatting changes.
- `terraform validate` should succeed.
- If Azure reports quota errors, stop and ask the instructor; do not repeatedly apply.
- If SSH fails, verify the public IP, key pair, username, and source CIDR.
- Never open SSH to `0.0.0.0/0` as a workaround.
- Never provide a private SSH key to Terraform.

## Cleanup — mandatory

1. Run `terraform plan -destroy`.
2. Review the complete destroy plan with the instructor.
3. Obtain explicit instructor authorization before running `terraform destroy`.
4. Run `terraform destroy` only after authorization.
5. Verify that the VNet, subnet, NSG, public IPs, NICs, associations, and VMs have been removed.
6. Confirm that the pre-existing student resource group remains.
7. Do not delete the student resource group or shared/course resources.

Do not leave billable lab infrastructure running after the exercise. If the instructor has not authorized deployment, no Azure resources should have been created by this lab.
