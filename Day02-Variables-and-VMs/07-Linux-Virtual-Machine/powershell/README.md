# Module 07 – PowerShell Instructions

## 1. Working directory and version

```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day02-Variables-and-VMs/07-Linux-Virtual-Machine/terraform"
Get-Location
terraform version
```

Confirm Terraform is exactly `1.12.2`.

## 2. Azure subscription and student resource group

```powershell
az account show --output table
az account list --output table
az account set --subscription "<TRAINING-SUBSCRIPTION-ID>"
az account show --query "{name:name,id:id,tenantId:tenantId}" --output table
az group show --name "rg-tf004-student01" --output table
```

Use your assigned resource group, not necessarily the example shown.

## 3. SSH key

```powershell
Get-ChildItem "$HOME/.ssh"
```

If required, create one:

```powershell
ssh-keygen -t ed25519 -f "$HOME/.ssh/tf004_student_ed25519" -C "tf004-student"
Get-Content "$HOME/.ssh/tf004_student_ed25519.pub"
```

Copy only the `.pub` contents into Terraform variables. Never expose or commit the private key.

## 4. SSH source CIDR

Determine the public IPv4 address of the machine that will initiate SSH. Enter it with `/32`, for example `203.0.113.10/32`. Do not assume your workstation and Cloud Shell have the same outbound address.

## 5. Local variables file

```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with the actual subscription ID, assigned resource group, SSH public key and workstation CIDR. Do not commit this file.

## 6. Initialise and validate

```powershell
terraform init
terraform fmt -check -recursive
terraform validate
terraform providers
```

Confirm AzureRM 4.74.0 and commit `.terraform.lock.hcl`. Do not commit `.terraform/`.

## 7. Review plan

```powershell
terraform plan
```

Check region, resource group, VM size, public IP and SSH source CIDR. Do not apply until the trainer authorises deployment.

## 8. Apply and connect – trainer-authorised only

```powershell
terraform apply
terraform output
terraform output -raw ssh_command
```

Connect using the matching private key, for example:

```powershell
ssh -i "$HOME/.ssh/tf004_student_ed25519" azureuser@<PUBLIC-IP>
```

Use the username and address from your own outputs.

## 9. Cleanup – trainer-authorised only

```powershell
terraform destroy
```

Review the destroy plan. Do not delete the student resource group.

> **IMPORTANT REGION UPDATE — UK SOUTH**
>
> This lab now uses **UK South (`uksouth`)** instead of **Norway East (`norwayeast`)**.
> Use `uksouth` for the Azure location when following this lab. If you created a
> `terraform.tfvars` file from an older copy, update its `location` value to
> `"uksouth"` before running Terraform. Do not use the previous `norwayeast`
> setting for Module 07.
