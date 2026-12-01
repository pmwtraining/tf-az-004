# Module 07 – Deploying a Linux Virtual Machine

## Objectives

By the end of this lab, students will be able to:

1. Configure Terraform and AzureRM using the course-pinned versions.
2. Use an existing student resource group as the deployment boundary.
3. Define variables for a Linux VM and supporting network resources.
4. Create a virtual network, subnet, NSG, public IP and network interface.
5. Deploy an Ubuntu 24.04 LTS Linux VM.
6. Configure SSH public-key authentication and disable password authentication.
7. Restrict inbound SSH to a specified workstation IPv4 CIDR.
8. Review Terraform plans, dependencies and outputs.
9. Verify the VM in Azure and connect using SSH.
10. Destroy lab resources and verify cleanup.

## Prerequisites

- Completed Modules 05 and 06.
- Azure Cloud Shell and Azure CLI authenticated to the training tenant.
- Contributor permissions scoped to the assigned student resource group.
- Terraform CLI exactly 1.12.2.
- Existing student resource group, such as `rg-tf004-student01`.
- SSH key pair; only its public key is supplied to Terraform.
- Public IPv4 address of the workstation that will initiate SSH, expressed as CIDR (preferably `/32`).

## Technical and cost controls

- Terraform CLI `1.12.2`; AzureRM `4.74.0`.
- Region `uksouth`.
- Existing student resource group only; this lab does not create a resource group.
- Local Terraform state; no backend configuration.
- The VM and Standard public IP are billable. Apply only when authorised by the trainer and destroy after the exercise.
- Public IP provides explicit outbound connectivity for newly created Azure VNets. Inbound TCP/22 is allowed only from the configured source CIDR.
- Never use `*` or `0.0.0.0/0` for SSH ingress.
- Password authentication is disabled.
- Never commit `terraform.tfvars`, private keys, state files, saved plans or `.terraform/`. Commit `.terraform.lock.hcl`.

## Resource design

| Resource | Purpose |
|---|---|
| Existing student resource group | Deployment boundary, read as a data source |
| Virtual network | `10.70.0.0/16` |
| Subnet | `10.70.1.0/24` |
| NSG | SSH from the configured workstation CIDR only |
| Standard static public IP | Explicit public connectivity |
| Network interface | Connects VM to subnet and public IP |
| Linux VM | Ubuntu 24.04 LTS, SSH key authentication |

The default VM size is `Standard_D2s_v5`. Confirm availability and quota in the training subscription before deployment. Change `vm_size` in local `terraform.tfvars` only if the trainer approves another size.

## Lab tasks

1. Verify working directory, branch and Terraform CLI version.
2. Select the `Terraform` training subscription and confirm the student resource group exists.
3. Generate or locate an SSH key pair. Keep the private key private.
4. Determine the public IPv4 address of the machine that will initiate SSH; use `/32` where possible.
5. Copy `terraform.tfvars.example` to `terraform.tfvars` and enter subscription ID, student RG, SSH public key and source CIDR.
6. Run `terraform init`, generate and inspect `.terraform.lock.hcl`.
7. Run formatting, validation and provider checks.
8. Review `terraform plan`; confirm all managed resources use the assigned student RG and the SSH source CIDR is restricted.
9. Apply only when authorised by the trainer.
10. Verify the VM, public IP, NSG and SSH access.
11. Destroy the lab resources when instructed and verify cleanup.

## Expected results

- Terraform version is 1.12.2.
- Lock file selects AzureRM 4.74.0.
- `terraform validate` succeeds.
- Plan contains one Linux VM and supporting network resources in the assigned student RG.
- SSH password authentication is disabled.
- NSG allows TCP/22 only from the configured workstation CIDR.
- Outputs show VM name, public/private IP addresses and SSH command.

## Validation

From `terraform/`, run `terraform fmt -check -recursive`, `terraform validate`, `terraform providers` and `terraform plan`. Review the plan before any apply.

## Troubleshooting

- **Resource group not found:** check active subscription and exact student RG name.
- **Authorization failure:** confirm Contributor access in the assigned RG and provider registration by the instructor.
- **VM size unavailable/quota:** ask the instructor for an approved size; change only `vm_size`.
- **SSH timeout:** verify workstation public IP, `/32` CIDR, NSG association, VM state and public IP.
- **SSH permission denied:** use the private key matching the public key supplied to Terraform.
- **Image not found:** verify Canonical Ubuntu 24.04 LTS image availability in `uksouth`.
- **Provider mismatch:** inspect `.terraform.lock.hcl`; do not routinely use `terraform init -upgrade`.

## Cleanup

Run `terraform destroy` only when instructed. Review the destroy plan and confirm it targets only this lab's resources. Verify VM, NIC, public IP, NSG, subnet and VNet are removed. Do not delete the student resource group.

> **IMPORTANT REGION UPDATE — UK SOUTH**
>
> This lab now uses **UK South (`uksouth`)** instead of **Norway East (`norwayeast`)**.
> Use `uksouth` for the Azure location when following this lab. If you created a
> `terraform.tfvars` file from an older copy, update its `location` value to
> `"uksouth"` before running Terraform. Do not use the previous `norwayeast`
> setting for Module 07.
