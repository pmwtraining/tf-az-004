# Module 08 – PowerShell Instructions

## 1. Enter the Terraform directory
```powershell
Set-Location "$HOME/clouddrive/tf-az-004/Day02-Variables-and-VMs/08-Windows-Virtual-Machine/terraform"
Write-Host "Working directory: $(Get-Location)"
```

## 2. Verify the course Terraform version
```powershell
terraform version
```
Stop unless the version is exactly `1.12.2`.

## 3. Configure inputs
```powershell
Copy-Item terraform.tfvars.example terraform.tfvars
```
Edit `terraform.tfvars` with your assigned resource group, subscription ID and workstation public IPv4 CIDR (for example `203.0.113.10/32`). The example address is documentation-only; replace it.

## 4. Set the administrator password
```powershell
$SecurePassword = Read-Host "Windows administrator password" -AsSecureString
$BSTR = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
try {
    $env:TF_VAR_admin_password = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
}
finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR)
    Remove-Variable SecurePassword, BSTR -ErrorAction SilentlyContinue
}
```
The password exists temporarily in the process environment so Terraform can read it. Do not put it in a file, script, command-line argument or screenshot.

## 5. Initialize and validate
```powershell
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
```powershell
Remove-Item Env:TF_VAR_admin_password -ErrorAction SilentlyContinue
```
