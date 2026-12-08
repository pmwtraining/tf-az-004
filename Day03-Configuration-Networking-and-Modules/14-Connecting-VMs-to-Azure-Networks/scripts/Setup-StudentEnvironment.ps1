Set-Location "/home/student01"
$ErrorActionPreference = "Stop"

$TerraformRoot = "/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks/terraform"
Set-Location -LiteralPath $TerraformRoot

if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw "Azure CLI is required." }
if (-not (Get-Command ssh-keygen -ErrorAction SilentlyContinue)) { throw "ssh-keygen is required." }

$account = az account show --output json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $account) { throw "Sign in with az login first." }
if ($account.name -ne "Terraform") { throw "Active subscription must be Terraform; found '$($account.name)'." }

$userName = [string]$account.user.name
if ($userName -notmatch '(student[0-9]{2})') { throw "Cannot derive studentNN from identity '$userName'." }
$student = $Matches[1]
$rg = "rg-tf004-$student"
$vnet = "vnet-tf004-$student"
$vm = "vm-tf004-$student"
$nic = "nic-tf004-$student"

az group show --name $rg --output none
if ($LASTEXITCODE -ne 0) { throw "Assigned resource group '$rg' does not exist." }
az network vnet show --resource-group $rg --name $vnet --output none
if ($LASTEXITCODE -ne 0) { throw "Module 12 VNet '$vnet' is missing." }
az network vnet subnet show --resource-group $rg --vnet-name $vnet --name snet-app --output none
if ($LASTEXITCODE -ne 0) { throw "Module 12 subnet snet-app is missing." }

$nsgId = az network vnet subnet show --resource-group $rg --vnet-name $vnet --name snet-app --query networkSecurityGroup.id --output tsv
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($nsgId) -or $nsgId -eq "None") {
    throw "snet-app has no NSG association; complete Module 13."
}

$keyDir = Join-Path $HOME ".ssh"
$keyFile = Join-Path $keyDir "tf004_$student"
New-Item -ItemType Directory -Path $keyDir -Force | Out-Null

if (-not (Test-Path "$keyFile.pub")) {
    if (Test-Path $keyFile) { throw "Private key exists but public key is missing: $keyFile. Restore the matching public key; refusing to overwrite the private key." }
    & ssh-keygen -q -t ed25519 -N "" -C "tf004-$student" -f $keyFile
    if ($LASTEXITCODE -ne 0) { throw "SSH key generation failed." }
}

$publicKey = (Get-Content -Raw "$keyFile.pub").Trim()
if (-not $publicKey.StartsWith("ssh-ed25519 ")) { throw "Expected an Ed25519 public key at $keyFile.pub." }

$vars = "terraform.tfvars.json"
if (Test-Path $vars) {
    Write-Host "PRESERVED: $vars already exists; no overwrite performed."
} else {
    $data = [ordered]@{
        subscription_id = [string]$account.id
        resource_group_name = $rg
        location = "norwaywest"
        vnet_name = $vnet
        subnet_name = "snet-app"
        vm_name = $vm
        nic_name = $nic
        vm_size = "Standard_D2s_v5"
        admin_username = "azureuser"
        admin_ssh_public_key = $publicKey
    }
    $json = $data | ConvertTo-Json -Depth 4
    $encoding = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText((Join-Path (Get-Location) $vars), $json + [Environment]::NewLine, $encoding)
    Write-Host "CREATED: $vars"
}

Write-Host "Subscription: $($account.name)"
Write-Host "Identity: $userName"
Write-Host "Resource group: $rg"
Write-Host "VNet/subnet: $vnet / snet-app"
Write-Host "NSG association: verified"
Write-Host "Region: norwaywest | VM size: Standard_D2s_v5"
Write-Host "SSH public key: $keyFile.pub; private key remains outside the repository."
