# Module 13 – Network Security Groups and Firewall Rules

**PMWI Terraform Associate 004 (Azure) – Day 03**

> **ENVIRONMENT CONFIGURATION**
> - Azure region: **Norway West (`norwaywest`)**
> - VM size standard for downstream modules: **Standard DSv5 series**
> - Use the assigned student resource group only: `rg-tf004-studentNN`.
> - Module 13 creates an NSG, two security rules and an association to the existing `snet-app` subnet. It does not create a VM.

## Purpose

Use Terraform to discover the VNet and application subnet created by Module 12, create a Network Security Group (NSG), define explicit inbound security rules, and associate the NSG with the application subnet.

## Baseline

- Terraform CLI `1.12.2`
- AzureRM provider `4.74.0` (`hashicorp/azurerm`)
- Azure region `norwaywest`
- Local Terraform state
- Assigned student resource group only

## Prerequisite

Module 12 must have been applied successfully. The following resources must exist in Azure:
- VNet: `vnet-tf004-studentNN`
- Subnet: `snet-app`

A Module 12 plan alone is insufficient. This module uses Azure data sources to query real Azure resources.

## Security design

This module creates:
- NSG `nsg-app-tf004-studentNN`
- Allow TCP 8080 from `VirtualNetwork` to the application subnet (priority 300)
- Deny inbound SSH TCP 22 from `Internet` (priority 4000)
- Association of the NSG with `snet-app`

Azure's built-in NSG default rules remain in place. The custom SSH deny is an explicit teaching rule; Azure already has a lower-priority default deny-all-inbound rule. The allow rule is evaluated before the custom deny due to its lower priority number.

## State ownership

Module 12 owns the VNet and subnets. Module 13 owns the NSG, its custom security rules and the subnet-to-NSG association. Module 14 discovers these resources and owns the NIC and VM. Do not manage the VNet or subnet as resources in this module.

## Workflow

1. Ensure Module 12 has been applied.
2. Run the shell-specific environment setup script.
3. Review `terraform/terraform.tfvars`.
4. Run the validation script to initialise, format-check, validate and plan.
5. Review the plan. It should create one NSG, two security rules and one subnet association.
6. Apply the reviewed plan for the practical lab.
7. Verify the NSG and association in Azure and inspect Terraform outputs.
8. Retain Module 13 resources until Module 14 has finished.
9. After Module 14 cleanup, destroy Module 13 resources, then Module 12 resources.

## Safety

No credentials or secrets belong in tfvars. Do not commit tfvars, state, plans, `.terraform/` or crash logs. Do not destroy the NSG while Module 14 still depends on it.
