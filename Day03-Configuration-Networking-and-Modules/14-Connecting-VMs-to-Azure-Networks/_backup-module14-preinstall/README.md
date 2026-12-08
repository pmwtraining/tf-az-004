# Module 14 — Connecting VMs to Azure Networks

> **Environment Configuration — REQUIRED**
>
> - Azure region: **Norway West (`norwaywest`)**
> - VM size: **Standard DSv5 series**; verify that the selected SKU is available in Norway West before deployment.
> - Terraform CLI: **1.12.2**
> - AzureRM provider: **4.74.0**
> - Terraform state: **Local**
> - Resource scope: **The assigned student resource group only**

## Status

Canonical module outline repaired. The Terraform lab implementation, shell workflows and provider lock file must be authored and validated before this module is considered release-ready.

## Purpose

Connect an Azure virtual machine to a segmented network through a network interface. Bring together VNets, subnets, NSGs, NICs and VMs while tracing Terraform resource dependencies.

## Estimated duration

**70 minutes — core practical lab; deployment only if authorised.**

Prioritise data-source lookups, NIC-to-subnet configuration, VM-to-NIC references, validation and plan interpretation. VM deployment is optional, requires explicit instructor authorisation and may incur charges.

## Learning objectives

By the end of this lab, students should be able to:

1. Explain how an Azure VM connects to a VNet through a network interface.
2. Identify the relationships between a VM, NIC, subnet, VNet and NSG.
3. Use Azure data sources to discover prerequisite network resources.
4. Use Terraform references to express dependencies between a NIC and VM.
5. Select an approved Standard DSv5-series VM size and understand regional SKU availability.
6. Interpret a Terraform plan and verify the intended network attachment.

## Prerequisites

- Complete Modules 12 and 13.
- Understand VNets, subnets, NSGs and security rules.
- Know the assigned student resource group and active classroom subscription.
- Understand that VM deployment can incur Azure charges.
- Ensure the Module 12 network and Module 13 NSG association exist in Azure, or use instructor-prepared equivalents.

## Environment and safety

1. Use the classroom subscription named **Terraform**.
2. Verify Terraform CLI is exactly **1.12.2**.
3. Use AzureRM provider **4.74.0**.
4. Set the location to `norwaywest`.
5. Select a suitable Standard DSv5-series SKU only after checking regional availability and classroom quota.
6. Use only the assigned student resource group.
7. Keep state local. Do not configure an Azure Storage backend in this module.
8. Do not commit `terraform.tfvars`, state files, saved plan files, credentials or the `.terraform/` directory.
9. Review cost implications before any VM deployment.
10. Do not run `terraform apply` or `terraform destroy` without explicit instructor authorisation.

## State ownership and prerequisite resources

Modules 12 and 13 own their respective network resources in separate local state files. Module 14 must not declare or manage those resources again.

Module 14 uses Azure data sources to look up the existing VNet, subnet and NSG in the assigned student resource group. It creates and manages only its own network interface and virtual machine resources.

**Important classroom dependency:** the VNet, subnet, NSG and subnet association must already exist in Azure for the data-source lookups to succeed. If students are not authorised to apply Modules 12 and 13, the instructor must prepare the prerequisite resources. A plan-only exercise does not create Azure resources for Module 14 to discover.

## Bash workflow

Bash instructions and any reusable Bash helper belong in `bash/`. The finished workflow must be independently tested in Azure Cloud Shell Bash. Keep Bash commands separate from PowerShell instructions.

## PowerShell workflow

PowerShell instructions and any reusable PowerShell helper belong in `powershell/`. The finished workflow must be independently tested in PowerShell 7. Keep PowerShell commands separate from Bash instructions.

## Terraform configuration

Terraform configuration belongs in `terraform/`.

Required baseline:

- Terraform constraint: `required_version = "= 1.12.2"`.
- Provider source: `hashicorp/azurerm`.
- AzureRM provider constraint: `version = "= 4.74.0"`.
- Provider registration behaviour: use the course-standard provider configuration.
- Azure location: `norwaywest`.
- Use variables for the assigned resource group, location, VM size and resource names.
- Use Azure data sources to look up the existing VNet, subnet and NSG.
- Create a NIC attached to the discovered subnet.
- Create a VM that references the NIC.
- Do not declare the VNet, subnet, NSG or subnet association as managed resources in this module.
- Generate and retain `.terraform.lock.hcl`.
- Do not commit real `terraform.tfvars`, state files, plan files, credentials or `.terraform/`.

## Exercises

1. Verify the active subscription, Terraform version and assigned resource group.
2. Look up the existing VNet, subnet and NSG using Azure data sources.
3. Create a network interface attached to the discovered subnet.
4. Configure a VM to use the NIC.
5. Select a suitable Standard DSv5-series size and explain the regional availability and quota checks required before deployment.
6. Use Terraform references to express the NIC-to-VM dependency.
7. Review the VM network configuration and explain how the subnet NSG controls traffic.
8. Run `terraform fmt -check`, initialise, validate and create a plan.
9. Explain the dependency chain and identify which resources this module owns.
10. Deploy only with explicit instructor authorisation. Review estimated costs first.

## Validation and evidence

The authored lab must pass:

- `terraform fmt -check`
- `terraform init -backend=false -input=false`
- `terraform validate -no-color`
- A plan using the assigned student configuration and existing prerequisite network, where appropriate.
- Verification that the lock file selects AzureRM `4.74.0`.
- Independent Bash and PowerShell workflow checks.
- A check that all managed resources remain within the assigned student resource group.
- A review of the selected VM SKU's regional availability and classroom quota before any deployment.

Capture only meaningful evidence: the data-source lookups, NIC-to-subnet configuration, VM-to-NIC reference, and successful validation/plan result. Avoid repetitive screenshots of generic command success.

A successful plan is not proof that resources have been deployed.

## Cleanup

If deployment is authorised, verify the proposed changes first. Cleanup must be limited to the NIC and VM created by this module. Preserve the VNet, subnet, NSG, subnet association, assigned resource group and resources belonging to other modules.

## Assessment

Students should be able to trace the VM-to-NIC-to-subnet-to-VNet relationship, explain NSG protection, identify implicit dependencies and interpret the Terraform plan.

## Certification alignment

Map the final authored exercises to the current Terraform Associate 004 exam objectives before course release. Do not claim an objective mapping until it has been checked.
