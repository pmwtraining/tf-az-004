# Module 08 – Windows Virtual Machine Screenshot Checklist

Capture genuine evidence from the student environment. Save images in this lab's `images/` directory.

| Number | Screenshot | Evidence | Complete |
|---|---|---|---|
| 01 | cloud-shell-environment.png | Repository and Module 08 working directory | [ ] |
| 02 | terraform-version.png | Terraform CLI 1.12.2 | [ ] |
| 03 | azure-region.png | Student resource group and configured deployment region (UK South) | [ ] |
| 04 | configuration-files.png | Windows VM, network, NSG and variable configuration | [ ] |
| 05 | terraform-init.png | Successful Terraform initialization | [ ] |
| 06 | provider-lock-file.png | AzureRM provider 4.74.0 in `.terraform.lock.hcl` | [ ] |
| 07 | terraform-validate.png | Successful Terraform validation | [ ] |
| 08 | rdp-source-restriction.png | RDP inbound rule restricted to the student's public IP/CIDR | [ ] |
| 09 | terraform-plan.png | Reviewed plan scoped to the assigned student resource group | [ ] |
| 10 | windows-vm-verification.png | Windows Server 2022 VM and network details, after authorized deployment | [ ] |
| 11 | rdp-connectivity.png | Successful RDP connection, if required by instructor | [ ] |
| 12 | cleanup-plan.png | Reviewed Terraform destroy plan | [ ] |
| 13 | cleanup-complete.png | Lab resources removed; student resource group preserved | [ ] |

## Screenshot standards

- Use genuine screenshots from the student environment.
- Keep commands and output readable.
- Redact passwords, tokens and secrets.
- Never display the Windows administrator password or its environment variable.
- Capture Bash and PowerShell evidence where applicable.
- Do not capture or publish Terraform state files or plan files.
- Do not run `terraform apply` or `terraform destroy` without instructor authorization.
- Remove checklist items only when the instructor confirms they are not applicable.
