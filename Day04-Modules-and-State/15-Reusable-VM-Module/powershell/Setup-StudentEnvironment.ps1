Set-Location "/home/student01"
$ErrorActionPreference = "Stop"

$Repo = "/home/student01/clouddrive/tf-az-004"
$TFDir = Join-Path $Repo "Day04-Modules-and-State/15-Reusable-VM-Module/terraform"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw "Azure CLI is required." }
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) { throw "Terraform CLI is required." }

$Account = az account show | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw "Authenticate to Azure first." }
if ($Account.name -ne "Terraform") { throw "Wrong subscription: $($Account.name)" }

$User = az ad signed-in-user show | ConvertFrom-Json
if ($LASTEXITCODE -ne 0) { throw "Unable to identify signed-in Azure user." }
if ($User.userPrincipalName -notmatch "(student\d+)") { throw "Cannot derive studentNN from $($User.userPrincipalName)" }
$Student = $Matches[1]

# This must be the delegate workstation's public IPv4, not automatically the Cloud Shell egress IP.
$DelegateIP = $env:TF004_DELEGATE_PUBLIC_IP
if ($DelegateIP -notmatch '^(\d{1,3}\.){3}\d{1,3}/32$') {
    throw 'Set TF004_DELEGATE_PUBLIC_IP to the delegate workstation public IPv4 /32, e.g. $env:TF004_DELEGATE_PUBLIC_IP = "203.0.113.10/32"'
}

$ResourceGroup = "rg-tf004-$Student"
$VNet = "vnet-tf004-$Student"
$NSG = "nsg-app-tf004-$Student"

az group show --name $ResourceGroup | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Missing resource group: $ResourceGroup" }
az network nsg show --resource-group $ResourceGroup --name $NSG | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Module 13 NSG not found: $NSG" }

$SSHKey = "/home/student01/.ssh/tf004_$Student"
$PublicKeyPath = "$SSHKey.pub"
if (-not (Test-Path $PublicKeyPath)) {
    New-Item -ItemType Directory -Force "/home/student01/.ssh" | Out-Null
    ssh-keygen -t ed25519 -N '""' -f $SSHKey
    if ($LASTEXITCODE -ne 0) { throw "SSH key generation failed." }
}

$TFVars = Join-Path $TFDir "terraform.tfvars"
if (Test-Path $TFVars) { throw "Existing terraform.tfvars preserved; inspect it manually." }
$PublicKey = (Get-Content $PublicKeyPath -Raw).Trim()

$Content = @"
subscription_id = "$($Account.id)"
resource_group_name = "$ResourceGroup"
location = "norwaywest"
vnet_name = "$VNet"
subnet_name = "snet-app"
network_security_group_name = "$NSG"
delegate_source_ip = "$DelegateIP"
vm_name = "vm-tf004-module15"
vm_size = "Standard_D2s_v5"
admin_username = "azureuser"
ssh_public_key = "$PublicKey"
"@

$Encoding = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($TFVars, $Content, $Encoding)
Write-Host "Created $TFVars for $Student." -ForegroundColor Green
Write-Host "SSH allowed only from $DelegateIP."
Write-Host "Private SSH key remains outside the repository."