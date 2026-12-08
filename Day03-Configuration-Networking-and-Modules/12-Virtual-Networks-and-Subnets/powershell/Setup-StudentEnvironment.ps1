Set-Location /home/student01/clouddrive/tf-az-004

$ErrorActionPreference = "Stop"

$ModuleDir = "/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets"
$TerraformDir = Join-Path $ModuleDir "terraform"
$TfvarsPath = Join-Path $TerraformDir "terraform.tfvars"

Write-Host "PMWI TF004 - MODULE 12 STUDENT ENVIRONMENT SETUP" -ForegroundColor Cyan

if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI (az) is not installed."
}
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform is not installed."
}

New-Item -ItemType Directory -Path $TerraformDir -Force | Out-Null

try {
    $Account = az account show --output json | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or -not $Account) {
        throw "Azure CLI is not authenticated. Sign in and select the training subscription."
    }
}
catch {
    throw "Could not read the active Azure account. Sign in with Azure CLI first. Details: $($_.Exception.Message)"
}

if ($Account.name -ne "Terraform") {
    throw "Active subscription is '$($Account.name)'; expected 'Terraform'. Select the correct subscription."
}

$SubscriptionId = [string]$Account.id
$UserName = [string]$Account.user.name

if ($SubscriptionId -notmatch '^[0-9a-fA-F-]{36}$') {
    throw "Could not determine a valid Azure subscription ID."
}

$StudentMatch = [regex]::Match($UserName, '(?i)student[0-9]{2}')
if (-not $StudentMatch.Success) {
    throw "Could not derive studentNN from Azure CLI identity '$UserName'. No tfvars file was created."
}

$ResourceGroup = "rg-tf004-$($StudentMatch.Value.ToLower())"
az group show --name $ResourceGroup --subscription $SubscriptionId --output none
if ($LASTEXITCODE -ne 0) {
    throw "Expected resource group '$ResourceGroup' was not found in the active Terraform subscription. No tfvars file was created."
}

if (Test-Path $TfvarsPath) {
    Write-Host "PRESERVED: Existing terraform.tfvars was not overwritten: $TfvarsPath" -ForegroundColor Yellow
    Write-Host "Review its subscription_id, resource_group_name and location before continuing."
}
else {
    @"
subscription_id     = "$SubscriptionId"
resource_group_name = "$ResourceGroup"
location            = "norwaywest"
"@ | Set-Content -Path $TfvarsPath -Encoding utf8
    Write-Host "CREATED: $TfvarsPath" -ForegroundColor Green
}

Write-Host ""
Write-Host "Environment summary"
Write-Host "Subscription:     $($Account.name)"
Write-Host "Student identity: $UserName"
Write-Host "Resource group:   $ResourceGroup"
Write-Host "Region:           norwaywest"
Write-Host "VM size standard: Standard DSv5 series (downstream modules)"
Write-Host ""
Write-Host "No credentials or secrets were written."
