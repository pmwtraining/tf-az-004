# Module 12 – Virtual Networks and Subnets

**PMWI Terraform Associate 004 (Azure)**<br>
**Day 03 – Configuration, Networking and Modules**

> **ENVIRONMENT CONFIGURATION**
> - Azure region: **Norway West (`norwaywest`)**
> - VM size standard for downstream modules: **Standard DSv5 series**
> - This module creates networking only; it does **not** create a virtual machine.
> - Deploy only into the assigned student resource group: `rg-tf004-studentNN`.

## Purpose

Build an Azure virtual network with two non-overlapping subnets using Terraform. The module introduces address spaces, subnet CIDR ranges, resource dependencies, outputs, and the relationship between a VNet and its subnets.

## Baseline

| Item | Standard |
|---|---|
| Terraform CLI | `1.12.2` |
| AzureRM provider | `4.74.0` |
| Provider source | `hashicorp/azurerm` |
| Region | `norwaywest` |
| State | Local Terraform state |
| Resource scope | Assigned student resource group only |

## Resources created

- One Azure Resource Manager virtual network.
- Two subnets within that VNet.

Default address plan:

| Network | CIDR |
|---|---|
| VNet | `10.40.0.0/16` |
| `snet-app` | `10.40.1.0/24` |
| `snet-data` | `10.40.2.0/24` |

The subnet ranges are contained within the VNet address space and do not overlap.

## Directory layout

```text
12-Virtual-Networks-and-Subnets/
├── README.md
├── STUDENT-GUIDE.md
├── INSTRUCTOR-GUIDE.md
├── SCREENSHOTS.md
├── bash/
│   ├── setup-student-env.sh
│   └── validate-module.sh
├── powershell/
│   ├── Setup-StudentEnvironment.ps1
│   └── Test-Module12.ps1
├── terraform/
│   ├── versions.tf
│   ├── provider.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   └── .gitignore
└── evidence/
```

## Student workflow

1. Open Azure Cloud Shell and select Bash or PowerShell.
2. Clone or open the course repository and change to the repository root.
3. Run the environment setup script for the shell in use.
4. Review `terraform/terraform.tfvars` and confirm it contains only the assigned subscription, resource group and expected region.
5. Change into the Terraform directory.
6. Run `terraform version`, `terraform init`, `terraform fmt -check`, `terraform validate` and `terraform plan`.
7. Review the plan. Confirm it proposes only the VNet and two subnets in the assigned resource group and Norway West.
8. Apply only when the instructor authorises deployment. The later Module 13 and 14 exercises discover these resources from Azure, so they must exist in Azure before those data-source exercises run.
9. Retain this module's local state until Modules 13 and 14 are complete.

## Important state ownership

This module owns the VNet and its two subnets in its own local state. Module 13 reads the VNet and subnet using Azure data sources and owns its NSG, security rules and subnet-to-NSG association. Module 14 reads the network resources and owns its NIC and VM.

Do not declare the same VNet or subnet as managed resources in Modules 13 or 14. Do not delete the VNet/subnets until the later modules have been completed and their dependent resources have been removed.

## Cleanup

Do not run `terraform destroy` immediately after Module 12 if the class is continuing to Modules 13 and 14. The VNet and subnets are prerequisites for those exercises. After all dependent resources have been removed, the instructor may authorise `terraform destroy` from this module's Terraform directory.

## Safety

- Do not put credentials, access tokens, passwords or service-principal secrets in `terraform.tfvars`.
- Do not commit `terraform.tfvars`, `.terraform/`, state files, plan files or crash logs.
- Do not change the subscription or resource group to a shared/instructor resource group.
- No Azure resource is created by `init`, `validate` or `plan`.
