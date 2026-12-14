# Module 15 — Screenshot Evidence Checklist

Course: PMWI Terraform Associate 004 — Azure
Terraform CLI: 1.12.2
AzureRM provider: 4.74.0

Capture genuine screenshots from the student environment. Store them in this module's `evidence/` directory. Redact credentials, tokens and other secrets. Never capture or commit private SSH keys, Terraform state files or saved plan files.

| Evidence ID | Filename | Required evidence | Status |
|---|---|---|---|
| M15-03 | `M15-03-reusable-vm-module-configuration.png` | Reusable Linux VM child-module configuration | Present — file checked |
| M15-04 | `M15-04-provider-configuration.png` | AzureRM provider configuration and pinned version | Present — file checked |
| M15-05 | `M15-05-terraform-format-validate.png` | Terraform formatting and successful validation | Present — file checked |
| M15-06 | `M15-06-terraform-plan.png` | Reviewed deployment plan before apply | Present — file checked |
| M15-07 | `M15-07-terraform-apply.png` | Successful Terraform apply result | Present — file checked |
| M15-08 | `M15-08-azure-vm-provisioned.png` | VM visible and running in Azure | Present — file checked |
| M15-09 | `M15-09-public-private-ip-outputs.png` | Terraform public and private IP outputs | Present — file checked |
| M15-10 | `M15-10-ssh-connection.png` | Successful SSH connection to the VM | Present — file checked |
| M15-11 | `M15-11-linux-login-verification.png` | `hostname`, `whoami` and `uname -a` output | Present — file checked |
| M15-SSH-01 | `M15-SSH-01-cloudshell-ip-and-plan.png` | Cloud Shell source-IP and SSH firewall plan evidence | Present — file checked |
| M15-12 | `M15-12-cleanup-verification.png` | VM, NIC, public IP and Module 15 SSH rule removed; shared networking preserved | Pending — capture after cleanup |

## Evidence verification

The documentation finalisation script checks that the ten existing evidence files are present and larger than 1 KB. This checks file presence and size only; it does not visually inspect screenshot contents.

## Cleanup evidence requirements

For M15-12, capture Azure CLI or portal evidence showing the Module 15 VM, NIC and public IP are absent, and the Module 15 SSH rule is absent. Also capture evidence that the student resource group, VNet, subnet and Module 13 NSG remain. Do not mark M15-12 complete until these checks have been performed.
