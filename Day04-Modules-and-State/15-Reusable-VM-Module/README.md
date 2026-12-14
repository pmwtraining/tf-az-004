# Module 15 — Reusable VM Module and Secure Delegate Access

**Course:** PMWI Terraform Associate 004 — Azure
**Terraform CLI:** 1.12.2
**AzureRM provider:** 4.74.0
**Region:** Norway West (`norwaywest`)
**State:** Local

## Purpose

Build a reusable Linux VM child module, deploy a VM into the existing student application subnet, and connect to it securely from the delegate workstation at the end of the lab.

## Learning objectives

1. Explain root and child module responsibilities.
2. Pass variables into a reusable module and return outputs.
3. Discover existing resource group, VNet, subnet and NSG with data sources.
4. Build the NIC-to-VM dependency chain.
5. Configure SSH public-key authentication.
6. Publish the VM through a Standard public IP.
7. Configure inbound SSH for the training exercise and compare unrestricted `/0` access with a trusted workstation `/32`.
8. Connect to the VM and verify the Linux environment.
9. Explain the cost and security implications of public IP connectivity.

## Prerequisites

- Complete Modules 12, 13 and 14.
- Terraform 1.12.2 and AzureRM 4.74.0.
- Azure CLI authenticated to the classroom `Terraform` subscription.
- Existing student resource group, VNet, `snet-app` and Module 13 NSG.
- Permission to create VM, NIC, public IP and one NSG security rule.
- SSH client on the delegate workstation.
- Delegate workstation public IPv4 address.

## Connectivity design

The module creates:
- One Linux VM.
- One NIC.
- One Standard static public IP.
- One narrowly scoped inbound SSH rule on the existing Module 13 NSG.

The NSG itself remains owned by Module 13. Module 15 manages only its own additional security-rule resource. The rule uses priority `250` and TCP destination port `22`. For this designated classroom deployment, `delegate_source_ip` is set to `0.0.0.0/0` so delegates can connect from different networks. This exposes SSH to all IPv4 sources and is a temporary training exception, not a production setting. The standard restricted configuration is a trusted public IPv4 address with `/32`.

No password authentication is enabled. SSH uses the student's private key, which remains outside the repository.

**Important:** Obtain the public IPv4 address from the delegate workstation/network that will originate the SSH connection. Do not assume the Cloud Shell outbound address is the same. If the delegate is behind NAT, use the public egress address visible to Azure. If that address changes, update the variable and apply the NSG rule change.

## Setup

First identify the public IPv4 address of the delegate workstation/network that will originate the SSH connection. Use an approved IP-check service or ask the network administrator. Do not assume that the Cloud Shell outbound IP is the same address.

The setup scripts are stored alongside the `terraform` directory. Run them from the Module 15 root directory using the paths below; do not run these relative paths from inside the `terraform` directory.

Change to the Module 15 root directory first:

### PowerShell

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/15-Reusable-VM-Module"
$env:TF004_DELEGATE_PUBLIC_IP = "YOUR.PUBLIC.IP.ADDRESS/32"
pwsh ./powershell/Setup-StudentEnvironment.ps1
```

### Bash

```bash
cd /home/student01
export TF004_DELEGATE_PUBLIC_IP="YOUR.PUBLIC.IP.ADDRESS/32"
bash /home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/15-Reusable-VM-Module/bash/setup-student-env.sh
```

After setup completes, enter the Terraform root directory for the build and review steps:

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/15-Reusable-VM-Module/terraform"
```

For Bash:

```bash
cd /home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/15-Reusable-VM-Module/terraform
```

The setup script discovers the signed-in student identity and assigned resource group, checks the Module 13 NSG, creates an SSH key if required, and writes `terraform.tfvars` only if it does not already exist.

The setup script discovers the signed-in student identity and assigned resource group, checks the Module 13 NSG, creates an SSH key if required, and writes `terraform.tfvars` only if it does not already exist.

## Build and review

Run the formatting, initialisation, validation and plan steps using the corresponding Bash or PowerShell validation script. Review the plan carefully. Expected new resources are a VM, NIC, public IP and one SSH security rule. Existing shared network resources must not be replaced.

Do not deploy until the instructor has reviewed and authorised the plan. VM and public IP resources incur Azure charges.

## Determine the Cloud Shell public IP address

The Module 15 SSH security rule restricts inbound SSH access to a specific public IPv4 address using a `/32` CIDR range.

When working from Azure Cloud Shell, determine its current public egress IP address before configuring `delegate_source_ip`.

**Important:** The Cloud Shell public IP may differ from the public IP of your Windows workstation. Use the address reported by the environment from which you intend to run SSH.

### Bash

Run in Azure Cloud Shell:

```bash
cd /home/student01

curl -s https://api.ipify.org
echo
```

To store the address and display the Terraform CIDR value:

```bash
CLOUDSHELL_IP=$(curl -s https://api.ipify.org)

echo "Cloud Shell public IP: $CLOUDSHELL_IP"
echo "Terraform CIDR: ${CLOUDSHELL_IP}/32"
```

### PowerShell

Run in Azure Cloud Shell:

```powershell
Set-Location "/home/student01"

$CloudShellIP = (Invoke-RestMethod -Uri "https://api.ipify.org").Trim()

Write-Host "Cloud Shell public IP: $CloudShellIP"
Write-Host "Terraform CIDR: $CloudShellIP/32"
```

### Configure Terraform

From the Module 15 `terraform` directory, update `terraform.tfvars`:

```hcl
delegate_source_ip = "YOUR_CLOUD_SHELL_IP/32"
```

Replace `YOUR_CLOUD_SHELL_IP` with the address returned by the command for the environment from which you will connect.

For example:

```hcl
delegate_source_ip = "135.220.92.108/32"
```

Keep the `/32` suffix. It restricts SSH access to that single IPv4 address.

Run the following commands to format, validate and review the proposed change:

```bash
terraform fmt
terraform validate
terraform plan -out=tfplan
```

Review the plan before applying it. The expected change is an update to the Module 15 SSH security rule, not replacement of the VM, NIC or public IP.

### Connectivity and security notes

- Cloud Shell egress IP addresses may change between sessions. Recheck the address if SSH connectivity stops working.
- If connecting from a Windows workstation, determine that workstation's public IP and configure the rule for that address instead.
- The IP reported inside Cloud Shell is not necessarily the IP reported by the delegate's workstation.
- Do not use `0.0.0.0/0` or `*` as the SSH source.
- Never place SSH private keys in the course repository.

## Connect at the end

After an authorised apply completes:

```bash
terraform output -raw public_ip_address
```

From the delegate workstation (not necessarily from Cloud Shell), connect using the private key corresponding to the public key supplied to Terraform.

### SSH private key location

For the standard student01 Cloud Shell setup, the SSH key pair is stored outside the course repository:

- **Private key:** `/home/student01/.ssh/tf004_student01`
- **Public key:** `/home/student01/.ssh/tf004_student01.pub`

The private key is used by the SSH client. The public key is supplied to Terraform during setup. For another student, replace `student01` in the filename with that student's identity (for example, `tf004_student02`).

From Cloud Shell, connect with:

```bash
ssh -i /home/student01/.ssh/tf004_student01 azureuser@PUBLIC_IP_ADDRESS
```

For a delegate workstation, use the equivalent local path to the private key. If the key is not present on that workstation, transfer it securely using an approved method; do not place it in the repository, upload it to GitHub, email it, or share it with other delegates. Keep private-key permissions restricted to the key owner.

```bash
ssh -i ~/.ssh/tf004_studentNN azureuser@PUBLIC_IP_ADDRESS
```

Replace `studentNN` and `PUBLIC_IP_ADDRESS` with the actual student identity and Terraform output. On Windows, use the equivalent path to the private key. Never copy the private key into the repository or share it with other delegates.

Verify the connection:

```bash
whoami
hostname
ip address
lsb_release -a
```

Expected result: the session authenticates as `azureuser` on the deployed Ubuntu VM.

If SSH fails, check:
1. The public IP output is correct.
2. The delegate's current public IP still matches `delegate_source_ip`.
3. The NSG contains `Allow-SSH-From-Delegate-Module15` at priority 250.
4. The NIC has the public IP attached.
5. The private key matches the configured public key.
6. TCP/22 is not blocked by the delegate's corporate network.

## Cost and cleanup

The VM, managed OS disk and Standard public IP are billable. Keep the deployment running only for the classroom exercise.

After the instructor authorises cleanup, destroy this module's resources using its Terraform state. Confirm the VM, NIC, public IP and Module 15 SSH rule are removed. Preserve the resource group, VNet, subnet and Module 13 NSG and its original rules.

Terraform state remains local. Do not configure remote state in this module.

## Training Lab: SSH Firewall Access

For this training exercise, the Module 15 SSH Network Security Group rule
permits TCP port 22 from all IPv4 addresses:

`delegate_source_ip = "0.0.0.0/0"`

The Terraform variable validation accepts either a single delegate workstation
IPv4 address with `/32` or this explicitly selected training value.

### Security requirements

- This is a temporary training-only configuration.
- `0.0.0.0/0` exposes SSH to all IPv4 addresses on TCP port 22.
- Use SSH public-key authentication only; keep password authentication disabled.
- Use disposable training resources and do not use this configuration in production.
- Restore a trusted public IPv4 `/32` after the exercise.
- Remove Module 15 lab-owned resources during the cleanup exercise.
- Preserve the shared resource group, VNet, subnet and Module 13 NSG.

### Verify the SSH rule

```powershell
az network nsg rule show `
  --resource-group rg-tf004-student01 `
  --nsg-name nsg-app-tf004-student01 `
  --name Allow-SSH-From-Delegate-Module15 `
  --query "{Priority:priority,Access:access,Protocol:protocol,Source:sourceAddressPrefix,Port:destinationPortRange}" `
  --output table
```

Expected source address: `0.0.0.0/0`.

## Training SSH firewall configuration

The current classroom configuration uses:

```hcl
delegate_source_ip = "0.0.0.0/0"
```

The Module 15 SSH rule is attached to the existing Module 13 NSG and permits TCP port 22 at priority `250`. The `/0` source is an intentional temporary training exception that permits SSH attempts from any IPv4 address. It is not suitable for production. Use SSH public-key authentication only, keep password authentication disabled, and restore a trusted delegate public IPv4 `/32` after the exercise.

The Terraform variable validation accepts either a trusted single-host `/32` or the explicitly selected training value `0.0.0.0/0`.

### Register an additional SSH public key without replacing the VM

If the original private key is unavailable, do not change `ssh_public_key` in `terraform.tfvars` and do not apply a plan that replaces the VM. Register an additional public key through Azure VMAccess instead. In this classroom environment, the replacement key paths are:

- Additional private key: `/home/student01/.ssh/tf004_student01_new`
- Additional public key: `/home/student01/.ssh/tf004_student01_new.pub`

From Azure Cloud Shell PowerShell, with the `Terraform` subscription selected and the VM running:

```powershell
az vm user update `
  --resource-group rg-tf004-student01 `
  --name vm-tf004-module15 `
  --username azureuser `
  --ssh-key-value "/home/student01/.ssh/tf004_student01_new.pub"
```

Discover the current VM public IP and connect:

```powershell
$VmPublicIP = (az network public-ip show `
  --resource-group rg-tf004-student01 `
  --name vm-tf004-module15-pip `
  --query ipAddress --output tsv).Trim()

ssh -i /home/student01/.ssh/tf004_student01_new `
  -o IdentitiesOnly=yes `
  "azureuser@$VmPublicIP"
```

After connecting, verify the account and host:

```bash
hostname
whoami
uname -a
```

Expected hostname: `vm-tf004-module15`; expected account: `azureuser`. Keep private keys outside the repository. Retain the original key pair and its backup until the additional key has been tested and course evidence has been captured.

## Expected deployment and verification

The Module 15 root module manages its VM, NIC, Standard public IP and the single Module 15 SSH security rule. It reads the existing student resource group, VNet and subnet, and uses the existing Module 13 NSG. The NSG itself and its pre-existing rules remain owned by Module 13.

Expected classroom VM details for the demonstrated student environment:

- VM: `vm-tf004-module15`
- Resource group: `rg-tf004-student01`
- Public IP observed during the exercise: `20.100.115.205` (may change if the public IP resource is recreated)
- Private IP observed during the exercise: `10.40.1.4`
- Subnet: `snet-app`
- SSH rule: `Allow-SSH-From-Delegate-Module15`, priority `250`, TCP/22

Verify the live rule with Azure CLI:

```powershell
az network nsg rule show `
  --resource-group rg-tf004-student01 `
  --nsg-name nsg-app-tf004-student01 `
  --name Allow-SSH-From-Delegate-Module15 `
  --query "{Priority:priority,Access:access,Protocol:protocol,Source:sourceAddressPrefix,Port:destinationPortRange}" `
  --output table
```

## Cleanup and resource ownership

After evidence capture and instructor approval, use the Module 15 Terraform state to destroy only resources managed by this module. Review the destroy plan before applying it. Expected Module 15 resources to be removed are:

- `vm-tf004-module15`
- `vm-tf004-module15-nic`
- `vm-tf004-module15-pip`
- `Allow-SSH-From-Delegate-Module15`

Do not delete the student resource group, VNet, subnet, Module 13 NSG, or any pre-existing NSG rules. Do not use Azure CLI to delete the shared networking resources. The Module 15 state remains local; do not configure remote state in this module.

Suggested controlled cleanup sequence from the Module 15 `terraform` directory:

```powershell
terraform plan -destroy -out=tfplan-module15-destroy
terraform show -no-color tfplan-module15-destroy
```

Check that the destroy plan contains only the four Module 15-owned resources listed above. If it includes shared networking resources or anything unexpected, stop and investigate. If the plan is correct and cleanup is authorised:

```powershell
terraform apply tfplan-module15-destroy
```

Verify that the VM, NIC and public IP no longer exist, and that the Module 15 SSH rule has been removed. Confirm the resource group, VNet, subnet, Module 13 NSG and its original rules remain. Capture the cleanup verification as `M15-12-cleanup-verification.png`.

## Evidence files

The screenshot checklist is maintained in `SCREENSHOTS.md`. Store genuine screenshots in `evidence/`. Do not include credentials, private keys, access tokens, Terraform state files or saved plans in the repository.
