# Instructor Guide — Module 14

## Outcomes
Learners read existing networking resources with data sources, create a NIC on the existing application subnet, attach it to a Linux VM, verify private addressing and the local application service, and explain subnet NSG inheritance and private-only access.

## Environment configuration
- Region: **Norway West (`norwaywest`)**
- VM size: **Standard DSv5 (`Standard_D2s_v5`)**
- Existing dependencies: Module 12 VNet/subnets and Module 13 NSG/subnet association.
- No public IP and no Internet-facing SSH.

## Pre-checks
- Module 12 VNet and `snet-app` exist.
- Module 13 NSG is associated with `snet-app`.
- NSG allows TCP 8080 from `VirtualNetwork` and denies Internet SSH.
- Active subscription and assigned resource group are correct.
- Confirm `Standard_D2s_v5` availability for the subscription in `norwaywest` before class deployment.

## State ownership
Module 14 manages only `azurerm_network_interface.vm` and `azurerm_linux_virtual_machine.vm`. Resource group, VNet and subnet are data sources. It must not create or manage an NSG or subnet association.

## Assessment prompts
- What resource connects the VM to the subnet?
- How does the VM reference its NIC?
- Why does the VM inherit the subnet NSG?
- Why is no public IP needed?
- What does the Run Command test demonstrate, and what does it not demonstrate?

## Agreed Day 03 cleanup
After all Modules 12–14 are complete, destroy in reverse dependency order:
1. Module 14 VM and NIC.
2. Module 13 NSG, rules and subnet association.
3. Module 12 VNet and subnets.
Preserve the student resource group and shared classroom resources.
