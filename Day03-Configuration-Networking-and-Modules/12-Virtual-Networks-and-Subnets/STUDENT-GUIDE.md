# Student Guide – Module 12: Virtual Networks and Subnets

> **ENVIRONMENT CONFIGURATION**
> - Azure region: **Norway West (`norwaywest`)**
> - VM size standard for downstream modules: **Standard DSv5 series**
> - Module 12 creates a VNet and two subnets only; no VM is deployed.
> - Use your assigned resource group only: `rg-tf004-studentNN`.

## Learning outcomes

By the end of this lab, you should be able to:

1. Explain the purpose of an Azure virtual network.
2. Describe how subnet CIDR ranges fit within a VNet address space.
3. Configure a VNet and two subnets with Terraform.
4. Use variables and outputs to make configuration reusable.
5. Explain why Terraform resource references establish dependencies.
6. Inspect a Terraform plan and identify the resources and scope before deployment.

## Network design

| Component | Name | Address |
|---|---|---|
| Virtual network | `vnet-tf004-studentNN` | `10.40.0.0/16` |
| Application subnet | `snet-app` | `10.40.1.0/24` |
| Data subnet | `snet-data` | `10.40.2.0/24` |

The two subnets are distinct, non-overlapping ranges contained inside the VNet address space.

## Part A – Prepare your student environment

Run the script for your selected shell from the repository root.

### Bash

```bash
cd /home/student01/clouddrive/tf-az-004
bash Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/bash/setup-student-env.sh
```

### PowerShell

```powershell
Set-Location /home/student01/clouddrive/tf-az-004
& ./Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/powershell/Setup-StudentEnvironment.ps1
```

The script discovers the active Azure subscription and signed-in user, derives the student number from the account name, verifies the corresponding resource group exists, and creates `terraform/terraform.tfvars` only if it does not already exist. If the student identity or resource group cannot be verified, the script stops. It does not write credentials or secrets.

Review the generated file. If it already existed, the script leaves it unchanged; check that its values are correct before continuing.

## Part B – Initialise and validate

### Bash

```bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/terraform
terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan
```

### PowerShell

```powershell
Set-Location /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/terraform
terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan
```

`terraform init` downloads the pinned provider and generates `.terraform.lock.hcl`. Keep the generated lock file with the course module. Do not manually invent provider checksums.

## Part C – Review the plan

Before any deployment, verify:

- Terraform CLI is `1.12.2`.
- AzureRM provider is `4.74.0`.
- The target resource group is your assigned `rg-tf004-studentNN`.
- The location is `norwaywest`.
- The plan contains one VNet and two subnets.
- The VNet CIDR is `10.40.0.0/16`.
- The subnet CIDRs are `10.40.1.0/24` and `10.40.2.0/24`.
- No VM, public IP, NSG, storage account or unrelated resource is proposed.

## Part D – Deploy (instructor-authorised activity)

Only after the instructor confirms that deployment is authorised:

### Bash and PowerShell

```bash
terraform apply
```

Review the proposed changes and enter `yes` only when the plan matches the checks above. This creates Azure resources and may incur charges. Keep the resources available for Modules 13 and 14.

## Part E – Inspect outputs

```bash
terraform output
```

The outputs identify the VNet name, resource group, address space and subnet IDs.

## Discussion and challenge tasks

1. Explain why `10.40.1.0/24` and `10.40.2.0/24` do not overlap.
2. Change the application subnet to another valid, non-overlapping `/24` inside the VNet. Run `terraform plan` and explain the proposed change. Do not apply without instructor approval.
3. Explain why the subnet resources refer to the VNet resource rather than repeating an independently typed VNet ID.
4. Explain why Module 13 uses data sources to find these resources instead of managing them again.
5. Identify the risks of allowing two separate Terraform state files to manage the same Azure resource.

## Cleanup

Do not destroy this module's resources while Modules 13 and 14 still depend on them. Cleanup is performed after dependent resources have been removed and only with instructor authorisation.
