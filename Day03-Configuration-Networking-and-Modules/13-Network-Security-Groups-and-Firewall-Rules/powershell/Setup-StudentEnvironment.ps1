Set-Location /home/student01/clouddrive/tf-az-004

$ErrorActionPreference = "Stop"
$ModuleDir = "/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules"
$TerraformDir = Join-Path $ModuleDir "terraform"
$TfvarsPath = Join-Path $TerraformDir "terraform.tfvars"

if (-not (Get-Command az -ErrorAction SilentlyContinue)) { throw "Azure CLI is not installed." }
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) { throw "Terraform is not installed." }
New-Item -ItemType Directory -Path $TerraformDir -Force | Out-Null

$Account = az account show --output json | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $Account) { throw "Azure CLI is not authenticated." }
if ($Account.name -ne "Terraform") { throw "Active subscription is '$($Account.name)'; expected 'Terraform'." }
if ([string]$Account.id -notmatch '^[0-9a-fA-F-]{36}$') { throw "Invalid Azure subscription ID." }

$UserName = [string]$Account.user.name
$StudentMatch = [regex]::Match($UserName, '(?i)student[0-9]{2}')
if (-not $StudentMatch.Success) { throw "Cannot derive studentNN from Azure CLI identity '$UserName'." }

$ResourceGroup = "rg-tf004-$($StudentMatch.Value.ToLower())"
$VnetName = "vnet-tf004-$($StudentMatch.Value.ToLower())"

az group show --name $ResourceGroup --subscription $Account.id --output none
if ($LASTEXITCODE -ne 0) { throw "Assigned resource group '$ResourceGroup' not found." }
az network vnet show --resource-group $ResourceGroup --name $VnetName --subscription $Account.id --output none
if ($LASTEXITCODE -ne 0) { throw "Required VNet '$VnetName' not found. Apply Module 12 first." }
az network vnet subnet show --resource-group $ResourceGroup --vnet-name $VnetName --name snet-app --subscription $Account.id --output none
if ($LASTEXITCODE -ne 0) { throw "Required subnet 'snet-app' not found. Apply Module 12 first." }

if (Test-Path $TfvarsPath) {
    Write-Host "PRESERVED: Existing terraform.tfvars was not overwritten. Verify all values." -ForegroundColor Yellow
}
else {
@"
subscription_id      = "$($Account.id)"
resource_group_name  = "$ResourceGroup"
location             = "norwaywest"
virtual_network_name = "$VnetName"
app_subnet_name      = "snet-app"
"@ | Set-Content -Path $TfvarsPath -Encoding utf8
    Write-Host "CREATED: $TfvarsPath" -ForegroundColor Green
}

Write-Host "Subscription: $($Account.name)"
Write-Host "Identity: $UserName"
Write-Host "Resource group: $ResourceGroup"
Write-Host "VNet: $VnetName"
Write-Host "Subnet: snet-app"
Write-Host "Region: norwaywest"
