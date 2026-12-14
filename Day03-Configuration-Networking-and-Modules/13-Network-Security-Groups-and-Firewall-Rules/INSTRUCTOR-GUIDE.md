# Instructor Guide – Module 13: Network Security Groups and Firewall Rules

> **ENVIRONMENT CONFIGURATION**
> - Azure region: **Norway West (`norwaywest`)**
> - VM size standard for downstream modules: **Standard DSv5 series**
> - Each student uses their assigned resource group.

## Duration and flow (60 minutes)

| Activity | Duration |
|---|---:|
| NSG concepts and rule evaluation | 10 min |
| Verify Module 12 prerequisite and setup | 10 min |
| Review Terraform data sources and NSG config | 10 min |
| Init, validate and plan | 10 min |
| Apply and inspect Azure association | 15 min |
| Review / challenge | 5 min |

## Prerequisites

- Module 12 VNet and `snet-app` exist in Azure.
- Active subscription `Terraform`.
- Student RG `rg-tf004-studentNN`.
- Terraform CLI 1.12.2 and AzureRM 4.74.0.
- `Microsoft.Network` resource provider registered.
- Student permissions to create NSGs, security rules and subnet associations.

## Expected plan

Four resources to add:
1. `azurerm_network_security_group.app`
2. `azurerm_network_security_rule.allow_app_tcp_8080`
3. `azurerm_network_security_rule.deny_ssh_from_internet`
4. `azurerm_subnet_network_security_group_association.app`

The VNet and subnet appear as data sources only. They must not be recreated.

## Teaching points

- NSGs are stateful packet filters applied at subnet or NIC scope.
- A rule includes priority, direction, access, protocol, source/destination address prefixes and source/destination ports.
- Lower priority numbers are evaluated first.
- Azure default NSG rules remain present even when custom rules are added.
- Data sources read existing infrastructure; they do not take ownership of it.
- The subnet association is a managed resource and must be removed before the subnet can be destroyed.

## Dependency sequence

Module 12 owns VNet/subnets. Module 13 reads the VNet and subnet, and owns NSG/rules/association. Module 14 reads the NSG and subnet and owns NIC/VM. Therefore:
- Do not destroy Module 13 before Module 14 finishes.
- Remove Module 14 VM/NIC first.
- Destroy Module 13 next.
- Destroy Module 12 last.

## Troubleshooting

| Symptom | Action |
|---|---|
| VNet data source not found | Confirm Module 12 was applied in the same subscription and student RG. |
| Subnet data source not found | Confirm subnet name is `snet-app` and VNet name matches the student. |
| `Microsoft.Network` error | Instructor verifies provider registration and student permissions. |
| Association reports subnet already associated | Inspect existing NSG association; do not overwrite an unrelated association without instructor review. |
| Existing tfvars is stale | Setup script preserves it by design; inspect and correct it deliberately. |

## Assessment

Student can explain NSG rule evaluation, distinguish data sources from managed resources, identify correct plan scope, and verify the NSG association.
