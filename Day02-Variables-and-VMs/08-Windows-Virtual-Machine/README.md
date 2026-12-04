# Module 08 – Windows Virtual Machine

## Purpose
Deploy a Windows Server 2022 Azure Edition virtual machine into the student's existing resource group using Terraform.

## Learning objectives
- Configure an AzureRM provider and Windows VM resource.
- Define a virtual network, subnet, network security group, public IP and NIC.
- Restrict inbound RDP access to the student's workstation public IP.
- Supply sensitive credentials through environment variables.
- Review Terraform plans and clean up lab resources safely.

## Prerequisites
- Completed the course environment setup and verified Terraform CLI **1.12.2**.
- Azure CLI authenticated to the training subscription named `Terraform`.
- Use only your assigned resource group, for example `rg-tf004-student01`.
- Obtain your current public IPv4 address and use it as a `/32` CIDR.
- Ensure the assigned resource group already exists. This lab must not create or delete it.

## Technical standards
- Terraform CLI: `= 1.12.2`.
- AzureRM provider: `= 4.74.0`.
- Azure region: `uksouth`.
- Terraform state: local for this lab.
- VM image: Windows Server 2022 Azure Edition.
- RDP: TCP/3389 from the workstation CIDR only. Never use `0.0.0.0/0` or `*`.
- VM size default: `Standard_D2s_v5`; use another size only with instructor approval and after checking quota/availability.
- Do not commit passwords, `.tfstate` files, plan files, `.terraform/`, or real `terraform.tfvars`.

## Resource design
Terraform creates a virtual network (`10.80.0.0/16`), subnet (`10.80.1.0/24`), network security group, public IP, network interface and Windows VM in the existing student resource group.

## Lab tasks
1. Open the `terraform` directory.
2. Verify Terraform CLI 1.12.2.
3. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your assigned resource group, subscription ID and workstation public IP CIDR.
4. Set the Windows administrator password in the `TF_VAR_admin_password` environment variable. Do not put it in a file or command-line argument.
5. Run `terraform init`, `terraform fmt -check`, `terraform validate` and `terraform plan`.
6. Review the plan. Confirm every resource is in your assigned resource group and the RDP source is your own `/32` CIDR.
7. Only apply when the instructor explicitly authorizes deployment.
8. Verify the VM, network interface, public IP and NSG in Azure Portal. RDP connectivity is optional and must follow instructor direction.

## Expected outputs
Terraform displays the VM name, public IP, private IP and RDP destination. The administrator password is never output.

## Validation and evidence
Capture the items listed in `SCREENSHOTS.md`. Ensure screenshots contain no passwords, tokens, personal secrets or other students' details.

## Troubleshooting
- **Quota or SKU unavailable:** stop and ask the instructor before changing VM size or image.
- **RDP blocked:** verify the workstation public IP has not changed and that the NSG rule is limited to that CIDR.
- **Authentication failure:** confirm the password meets Azure Windows VM complexity requirements; reset the environment variable securely and retry the plan.
- **Provider or CLI mismatch:** stop. Do not upgrade the course baseline.

## Final cleanup and destroy
This is a billable VM lab. Do not leave resources running after the exercise.

1. Confirm you are in this module's `terraform` directory and using Terraform 1.12.2.
2. Run `terraform state list` and review the resources managed by this lab.
3. Run `terraform plan -destroy -out=cleanup.tfplan`.
4. Review the destroy plan. It must contain only this lab's VM and supporting network resources.
5. Obtain instructor authorization before running `terraform destroy`.
6. Run `terraform destroy` and approve only after checking the displayed plan.
7. Verify the VM, NIC, public IP, NSG, subnet and virtual network have been removed from Azure.
8. Confirm the assigned student resource group still exists. **Do not delete the student resource group.**
9. Remove local Terraform working files and state only after the instructor confirms cleanup and any required evidence has been retained. Never commit state or plan files.
10. Unset the password environment variable and close the Cloud Shell session when finished.

Do not run `terraform apply` or `terraform destroy` without explicit instructor authorization.

## Terraform Associate 004 certification alignment

This lab supports the following official HashiCorp Terraform Associate 004 objectives.

| Objective | Coverage | Practical evidence |
|---|---|---|
| 2a | Covered | Provider installation, version constraints and dependency lock file |
| 2b | Covered | AzureRM provider configuration |
| 2d | Partial | Terraform state is used to track managed resources |
| 3a | Covered | Core Terraform workflow |
| 3b | Covered | Initialize working directory |
| 3c | Covered | Validate configuration |
| 3d | Covered | Generate and review execution plan |
| 3e | Covered | Apply authorized infrastructure changes |
| 3f | Covered | Destroy Terraform-managed infrastructure |
| 3g | Covered | Format Terraform configuration |
| 4a | Covered | Resource and data blocks |
| 4b | Covered | Cross-resource references |
| 4c | Covered | Input variables and output values |
| 4f | Partial | Implicit resource dependencies |
| 4h | Partial | Sensitive input variables and credential handling |
| 6a | Partial | Local state backend |
| 7b | Covered | Inspect Terraform state using CLI commands |

### Certification coverage limitations

This lab does not provide complete coverage of every related certification objective.

The following topics must be taught in other course modules:

- Explicit lifecycle rules, including `depends_on` and `create_before_destroy`.
- Custom validation conditions, preconditions and postconditions.
- Ephemeral values and write-only arguments.
- Vault-based secrets management.
- Remote state configuration and state locking.

These topics must be mapped to their relevant Terraform Associate 004 objectives in future labs. Do not claim they are covered by Module 08.

Azure-specific knowledge is used to demonstrate Terraform concepts. Azure service knowledge itself is not a Terraform Associate examination objective.

Official reference:
https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-review-004

## Cleanup script

The instructor-approved PowerShell cleanup script is located at:

`scripts/Destroy-TF004-Module08.ps1`

Run it from Azure Cloud Shell PowerShell when the instructor authorizes cleanup:

```powershell
Set-Location "/usr/csuser/clouddrive/tf-az-004/Day02-Variables-and-VMs/08-Windows-Virtual-Machine/scripts"
./Destroy-TF004-Module08.ps1
```

The script checks Terraform and provider versions, the assigned student resource group, workspace and expected Terraform state. It generates and displays a destroy plan before requesting the explicit `DESTROY-MODULE08` approval token.

The assigned student resource group is preserved. Do not run this script without instructor authorization.
