# Instructor Guide – Module 12: Virtual Networks and Subnets

> **ENVIRONMENT CONFIGURATION**
> - Azure region: **Norway West (`norwaywest`)**
> - VM size standard for downstream modules: **Standard DSv5 series**
> - Module 12 provisions networking only; it does not create a VM.
> - Each student must use their assigned resource group.

## Delivery intent

Introduce Azure network segmentation through a small, predictable Terraform configuration. Emphasise CIDR containment, non-overlapping subnet ranges, Terraform references and state ownership boundaries.

## Suggested delivery

| Activity | Duration |
|---|---:|
| VNet and subnet concepts / address plan | 10 min |
| Student environment discovery and configuration | 10 min |
| Review Terraform configuration | 10 min |
| Init, format, validate and plan | 15 min |
| Plan review and discussion | 10 min |
| Instructor-authorised apply / output inspection | 5 min |
| **Total** | **60 min** |

## Prerequisites

- Azure CLI authenticated in Cloud Shell.
- Active subscription named `Terraform`.
- Student account naming includes `studentNN` (for example `student01@...`).
- Matching resource group `rg-tf004-studentNN` exists.
- Terraform CLI `1.12.2`.
- Network resource provider registered or registration permissions available. The provider configuration sets `resource_provider_registrations = "none"` to avoid automatic subscription-wide registration; the instructor should ensure `Microsoft.Network` is registered before the class.
- AzureRM provider `4.74.0` can be downloaded during `terraform init`.

## Instructor preparation

1. Confirm each student's account maps to the correct resource group.
2. Confirm `Microsoft.Network` is registered in the training subscription.
3. Confirm Azure permissions allow the student to create VNets and subnets inside their assigned resource group.
4. Confirm the class understands that deployment creates billable Azure resources, even though the network resources are generally low-cost compared with compute.
5. Decide whether students will apply Module 12. Modules 13 and 14 use Azure data sources and therefore require the VNet and subnets to exist in Azure, not merely in a local Terraform plan.
6. If using instructor-prepared shared prerequisites instead, adapt the student variables and resource names deliberately; do not allow multiple independent states to manage the same resources.

## Teaching points

- A VNet defines the private address space for resources in an Azure virtual network.
- Subnets divide the VNet address space into logical segments.
- Subnet CIDRs must be contained within the VNet address space and must not overlap.
- Terraform references such as `azurerm_virtual_network.training.id` establish an implicit dependency.
- Outputs expose identifiers for inspection and later learning.
- The local state in this module owns only the VNet and two subnets.
- Module 13 and 14 must discover these resources through data sources; they must not recreate them as managed resources.

## Expected plan

A first plan should show three managed resources to add:
- `azurerm_virtual_network.training`
- `azurerm_subnet.app`
- `azurerm_subnet.data`

No compute, public IP, NSG or storage resources should appear.

## Troubleshooting

| Symptom | Likely cause / action |
|---|---|
| Setup script cannot derive student number | Confirm the Azure CLI signed-in user name contains `studentNN`; do not guess the resource group. |
| Resource group not found | Check active subscription and assigned resource group mapping. |
| `Microsoft.Network` registration error | Instructor checks provider registration and student permissions. |
| Provider download fails | Check Cloud Shell connectivity and retry `terraform init`. |
| Plan shows wrong region or RG | Stop; inspect `terraform.tfvars` and active subscription. |
| Existing `terraform.tfvars` not updated | Expected safety behaviour; review it manually and preserve it unless explicitly authorised to replace it. |

## Cross-module dependency warning

Module 13 queries the VNet and subnet from Azure and creates an NSG plus association. Module 14 queries the VNet, subnet and NSG and creates a NIC and VM. If Module 12 is not applied, the Module 13 data-source lookups cannot find the network. If Module 13 is not applied, Module 14 cannot find its NSG. Plan-only work is not sufficient to create these prerequisites.

## Assessment criteria

- Correct Terraform/provider versions.
- Correct student resource group and Norway West location.
- Valid VNet address space and non-overlapping subnet CIDRs.
- Clean `terraform fmt`, successful `terraform validate`.
- Plan contains only the expected three resources.
- Student can explain implicit dependencies and state ownership.

## Cleanup control

Do not destroy Module 12 resources until Modules 13 and 14 have been cleaned up. Confirm dependent NICs/VMs and NSG associations are removed before authorising destruction of the VNet/subnets.
