# Module 14 — Connecting VMs to Azure Networks

**PMWI Terraform Associate 004 | Terraform 1.12.2 | AzureRM 4.74.0**

## Environment configuration — mandatory
- **Azure region:** Norway West (`norwaywest`)
- **VM size:** Standard DSv5 series (`Standard_D2s_v5`)
- **Resource group:** assigned `rg-tf004-studentNN`
- **Network:** existing Module 12 VNet and `snet-app`
- **Security:** existing Module 13 subnet-level NSG
- **Public IP:** none

> **Cost warning:** this lab creates a billable VM and managed OS disk. Keep the VM running only as long as needed for the practical. Do not destroy it until the instructor confirms Modules 12–14 are complete.

## Learning outcomes
1. Read existing Azure networking resources using Terraform data sources.
2. Create a NIC attached to an existing subnet.
3. Attach the NIC to a Linux VM.
4. Explain how the subnet NSG applies to the VM.
5. Verify the VM's private IP, subnet attachment and HTTP service.
6. Explain the security benefit of omitting a public IP.

## Ownership boundaries
- Module 12 owns the VNet and subnets.
- Module 13 owns the NSG, rules and subnet association.
- Module 14 reads those resources and owns only the NIC and Linux VM.
- The VM is attached to `snet-app`, so it inherits the subnet-level NSG.
- The existing NSG allows TCP 8080 from `VirtualNetwork` and denies Internet SSH.
- No public IP, NSG, VNet, subnet or subnet association is created by this module.

## Prerequisites
Complete and verify Modules 12 and 13. Sign in to Azure CLI and select the `Terraform` subscription. Use Terraform CLI 1.12.2.

## Setup — Bash
```bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks/terraform
bash ../scripts/setup-student-env.sh
```

## Setup — PowerShell
```powershell
Set-Location /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks/terraform
& ../scripts/Setup-StudentEnvironment.ps1
```

The setup scripts discover the active subscription and student identity, derive the assigned resource group, verify the existing VNet/subnet/NSG association, and create a local SSH key if necessary. The private key remains under `~/.ssh`; only the public key is written to the local ignored variables file. Existing `terraform.tfvars.json` is preserved.

## Validate and deploy
```bash
terraform version
terraform init -input=false
terraform fmt -check
terraform validate
terraform plan
```
Review the plan. It must create only the Module 14 NIC and Linux VM. Confirm `norwaywest`, `Standard_D2s_v5`, no public IP and the correct student resource group.

The standing TF-004 lab authorisation permits deployment after validation:
```bash
terraform apply -auto-approve
```

## Verify
```bash
az vm show --resource-group rg-tf004-student01 --name vm-tf004-student01 --show-details --query "{name:name,location:location,privateIps:privateIps,powerState:powerState}" --output table
az network nic list --resource-group rg-tf004-student01 --query "[].{name:name,privateIP:ipConfigurations[0].privateIPAddress,subnet:ipConfigurations[0].subnet.id}" --output table
az vm run-command invoke --resource-group rg-tf004-student01 --name vm-tf004-student01 --command-id RunShellScript --scripts "curl --fail --silent http://127.0.0.1:8080/"
```
Replace the sample student resource group and VM name if using another student identity. The Run Command test checks the local HTTP service through Azure's control plane; it does not prove Internet reachability.

## Safety
Do not add a public IP or Internet-facing SSH rule. Do not modify Module 12/13 state. Do not run `terraform destroy` until Modules 12–14 are complete and the instructor confirms the agreed reverse-order cleanup.
