# Student Guide – Module 13: Network Security Groups and Firewall Rules

> **ENVIRONMENT CONFIGURATION**
> - Azure region: **Norway West (`norwaywest`)**
> - VM size standard for downstream modules: **Standard DSv5 series**
> - Assigned resource group only: `rg-tf004-studentNN`.

## Learning outcomes

- Explain how an Azure NSG filters inbound and outbound traffic.
- Distinguish source, destination, protocol, port, action and priority.
- Read an existing VNet and subnet through Terraform data sources.
- Create NSG rules and associate an NSG with a subnet.
- Explain how rule priority affects evaluation.
- Review and apply a Terraform plan safely.

## Prerequisite check

Module 12 must already have been applied. The VNet `vnet-tf004-studentNN` and subnet `snet-app` must exist in Azure. If they do not exist, stop and ask the instructor to resolve the prerequisite; do not create a second VNet in this module.

## Part A – Setup

### Bash

```bash
cd /home/student01/clouddrive/tf-az-004
bash Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/bash/setup-student-env.sh
```

### PowerShell

```powershell
Set-Location /home/student01/clouddrive/tf-az-004
& ./Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/powershell/Setup-StudentEnvironment.ps1
```

The setup script discovers the active subscription and signed-in student, verifies the expected resource group, VNet and subnet exist, and creates `terraform.tfvars` only if it is absent. Existing tfvars are preserved.

## Part B – Validate and plan

### Bash

```bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/terraform
terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan
```

### PowerShell

```powershell
Set-Location /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/terraform
terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan
```

Check the plan proposes only:
- One NSG.
- Two custom NSG security rules.
- One association to the existing `snet-app` subnet.

Confirm the assigned resource group and `norwaywest` location. No VNet, subnet, VM or public IP should be created.

## Part C – Understand the rules

| Rule | Priority | Direction | Source | Protocol / port | Action |
|---|---:|---|---|---|---|
| Allow app TCP 8080 | 300 | Inbound | VirtualNetwork | TCP / 8080 | Allow |
| Deny SSH from Internet | 4000 | Inbound | Internet | TCP / 22 | Deny |

Lower priority numbers are evaluated first. The allow rule therefore takes precedence for its matching traffic. The explicit SSH deny is a teaching example; Azure also has a built-in default deny inbound rule.

## Part D – Apply and inspect

After reviewing the plan, apply the configuration:

```bash
terraform apply
```

Review the proposed changes and confirm. This creates Azure resources. Then inspect:

```bash
terraform output
az network nsg show --resource-group <your-resource-group> --name <your-nsg-name> --output table
az network vnet subnet show --resource-group <your-resource-group> --vnet-name <your-vnet-name> --name snet-app --query networkSecurityGroup.id --output tsv
```

Do not copy placeholder values literally; use the names reported by your setup script and Terraform outputs.

## Challenge

1. Change the allowed application port from TCP 8080 to TCP 8443. Run a plan and explain the in-place change. Apply only after instructor review.
2. Add a second allow rule for TCP 443 from `VirtualNetwork`, using a unique priority.
3. Explain why an NSG can be associated with a subnet or a network interface.
4. Explain why the data source reads the Module 12 subnet instead of declaring a new subnet resource.
5. Explain why rule priority 300 is evaluated before priority 4000.

## Cleanup

Do not destroy Module 13 while Module 14 still depends on its NSG. After Module 14 is complete and its VM/NIC resources have been removed, destroy Module 13. Destroy Module 12 networking only after Module 13's association and NSG are gone.
