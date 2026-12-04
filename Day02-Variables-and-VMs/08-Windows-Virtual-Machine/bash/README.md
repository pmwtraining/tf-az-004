# Module 08 – Bash Instructions

## 1. Enter the Terraform directory
```bash
cd "$HOME/clouddrive/tf-az-004/Day02-Variables-and-VMs/08-Windows-Virtual-Machine/terraform"
pwd
```

## 2. Verify the course Terraform version
```bash
terraform version
```
Stop unless the version is exactly `1.12.2`.

## 3. Configure inputs
```bash
cp terraform.tfvars.example terraform.tfvars
chmod 600 terraform.tfvars
```
Edit `terraform.tfvars` with your assigned resource group, subscription ID and workstation public IPv4 CIDR (for example `203.0.113.10/32`). The example address is documentation-only; replace it.

## 4. Set the administrator password
```bash
read -rsp "Windows administrator password: " TF_VAR_admin_password
echo
export TF_VAR_admin_password
```
Do not place the password in a file, script, command-line argument or screenshot.

## 5. Initialize and validate
```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
```
Review the plan. Confirm the resource group is yours and the RDP source is your own `/32`. Do not apply unless explicitly authorized by the instructor.

## 6. Optional deployment verification
Only after instructor authorization, run `terraform apply`. Verify the VM and supporting network resources in Azure Portal.

## 7. Final cleanup and destroy
1. Review `terraform state list`.
2. Create and inspect a destroy plan: `terraform plan -destroy -out=cleanup.tfplan`.
3. Confirm it contains only this lab's VM and network resources.
4. Obtain instructor authorization.
5. Run `terraform destroy` and approve only after reviewing the displayed plan.
6. Verify the VM, NIC, public IP, NSG, subnet and VNet are removed.
7. Confirm the student resource group remains. Never delete it.
8. After instructor confirmation and evidence retention, remove local state/working files as directed.

## 8. Clear the secret
```bash
unset TF_VAR_admin_password
```
