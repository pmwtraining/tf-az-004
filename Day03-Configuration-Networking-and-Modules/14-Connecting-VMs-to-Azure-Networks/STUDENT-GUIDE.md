# Student Guide — Module 14: Connecting VMs to Azure Networks

## Environment configuration — check first
| Setting | Required value |
|---|---|
| Azure region | **Norway West (`norwaywest`)** |
| VM size | **Standard DSv5 — `Standard_D2s_v5`** |
| Resource group | Assigned `rg-tf004-studentNN` |
| VNet/subnet | Existing Module 12 VNet / `snet-app` |
| NSG | Existing Module 13 subnet-level NSG |
| Public IP | None |

**Cost:** a running VM and its managed OS disk incur charges. Keep the VM only as long as needed. Preserve the shared Day 03 network until the instructor confirms cleanup.

## Practical tasks
1. Confirm Azure CLI is signed in to subscription `Terraform`.
2. Run the student environment setup script.
3. Review the generated `terraform.tfvars.json` without sharing its contents publicly.
4. Run `terraform init`, `terraform fmt -check`, `terraform validate` and `terraform plan`.
5. Inspect the plan: only one NIC and one Linux VM should be created.
6. Apply the configuration.
7. Inspect the VM's private IP and NIC subnet attachment.
8. Use Azure Run Command to request `http://127.0.0.1:8080/`.
9. Explain the inherited subnet NSG and why there is no public IP.

## Concepts
A NIC connects a VM to a subnet. The VM references the NIC through `network_interface_ids`. Terraform data sources read resources created in earlier modules without taking ownership of them. An NSG associated with the subnet applies to network interfaces attached to that subnet. Azure Run Command uses the Azure control plane and does not require inbound Internet SSH.

## Expected result
- One NIC and one Linux VM in the assigned resource group.
- Region `norwaywest`; size `Standard_D2s_v5`.
- NIC connected to `snet-app`.
- Private IP, no public IP.
- HTTP response from the simple service on port 8080.

See `SCREENSHOTS.md` for the small set of required learning evidence.
