Set-Location (Join-Path $PSScriptRoot "../terraform")
$ErrorActionPreference = "Stop"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Terraform Associate 004 - Lab04" -ForegroundColor Cyan
Write-Host " Pre-deployment checks" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ExpectedTerraform = "1.12.2"
$ExpectedProvider = "4.74.0"
$ExpectedLocation = "norwayeast"

$TerraformDirectory = Join-Path $PSScriptRoot "../terraform"
Set-Location $TerraformDirectory

# Read student-specific Terraform variables
$TfVarsPath = Join-Path $TerraformDirectory "terraform.tfvars"

if (-not (Test-Path $TfVarsPath)) {
    throw "terraform.tfvars is missing. Copy terraform.tfvars.example and configure it first."
}

$TfVars = Get-Content $TfVarsPath -Raw

function Get-TfVar {
    param([string]$Name)

    $Pattern = '(?m)^\s*' + [regex]::Escape($Name) + '\s*=\s*"([^"]+)"\s*$'
    $Match = [regex]::Match($TfVars, $Pattern)

    if (-not $Match.Success) {
        throw "Missing or invalid '$Name' in terraform.tfvars."
    }

    return $Match.Groups[1].Value
}

$SubscriptionId = Get-TfVar "subscription_id"
$ExpectedResourceGroup = Get-TfVar "resource_group_name"
$ExpectedLocationFromFile = Get-TfVar "location"
$StorageName = Get-TfVar "storage_account_name"

if ($SubscriptionId -notmatch '^[0-9a-fA-F-]{36}$') {
    throw "The subscription_id in terraform.tfvars is not a valid GUID."
}

if ($ExpectedResourceGroup -notmatch '^rg-tf004-student[0-9]{2}$') {
    throw "Resource group must use the assigned rg-tf004-studentNN naming pattern."
}

if ($ExpectedLocationFromFile -ne $ExpectedLocation) {
    throw "This lab must use $ExpectedLocation."
}

if ($StorageName -notmatch '^sttf004student[0-9]{2}[a-z0-9]{3,8}$') {
    throw "Storage Account name does not match the Lab04 naming standard."
}

# 1. Terraform version
Write-Host "[1/7] Checking Terraform version..."
$VersionOutput = terraform version -json | ConvertFrom-Json

if ($LASTEXITCODE -ne 0 -or $VersionOutput.terraform_version -ne $ExpectedTerraform) {
    throw "Expected Terraform $ExpectedTerraform."
}

Write-Host "PASS: Terraform $ExpectedTerraform" -ForegroundColor Green

# 2. Azure CLI
Write-Host "`n[2/7] Checking Azure CLI..."
$AzVersion = az version --query '"azure-cli"' -o tsv

if ($LASTEXITCODE -ne 0 -or -not $AzVersion) {
    throw "Azure CLI is unavailable."
}

Write-Host "PASS: Azure CLI $AzVersion" -ForegroundColor Green

# 3. Azure subscription
Write-Host "`n[3/7] Checking Azure subscription..."
$AccountJson = az account show -o json

if ($LASTEXITCODE -ne 0) {
    throw "Unable to read the selected Azure subscription. Run az login."
}

$Account = $AccountJson | ConvertFrom-Json

if ($Account.id -ne $SubscriptionId) {
    throw "Selected subscription does not match subscription_id in terraform.tfvars. Select the correct subscription before continuing."
}

Write-Host "PASS: Subscription $($Account.name)" -ForegroundColor Green

# 4. Assigned student resource group
Write-Host "`n[4/7] Checking assigned resource group..."
$ResourceGroupJson = az group show --name $ExpectedResourceGroup -o json

if ($LASTEXITCODE -ne 0) {
    throw "Cannot access resource group $ExpectedResourceGroup."
}

$ResourceGroup = $ResourceGroupJson | ConvertFrom-Json

if ($ResourceGroup.location -ne $ExpectedLocation) {
    throw "Resource group is in $($ResourceGroup.location), not $ExpectedLocation."
}

Write-Host "PASS: $ExpectedResourceGroup ($ExpectedLocation)" -ForegroundColor Green

# 5. Storage Account name availability
Write-Host "`n[5/7] Checking Storage Account name..."
$NameCheckJson = az storage account check-name --name $StorageName -o json

if ($LASTEXITCODE -ne 0) {
    throw "Azure could not check Storage Account name availability."
}

$NameCheck = $NameCheckJson | ConvertFrom-Json

if (-not $NameCheck.nameAvailable) {
    throw "Storage Account name '$StorageName' is unavailable: $($NameCheck.message)"
}

Write-Host "PASS: $StorageName is available" -ForegroundColor Green

# 6. Provider lock file
Write-Host "`n[6/7] Checking AzureRM provider lock file..."

$LockFile = Join-Path $TerraformDirectory ".terraform.lock.hcl"

if (-not (Test-Path $LockFile)) {
    throw ".terraform.lock.hcl is missing."
}

$LockContent = Get-Content $LockFile -Raw
$ProviderPattern = '(?s)provider\s+"registry\.terraform\.io/hashicorp/azurerm"\s*\{.*?version\s*=\s*"' + [regex]::Escape($ExpectedProvider) + '"'

if ($LockContent -notmatch $ProviderPattern) {
    throw "AzureRM provider must be locked to version $ExpectedProvider."
}

Write-Host "PASS: AzureRM provider $ExpectedProvider" -ForegroundColor Green

# 7. Terraform configuration
Write-Host "`n[7/7] Checking Terraform configuration..."

terraform fmt -check
if ($LASTEXITCODE -ne 0) {
    throw "Terraform formatting check failed."
}

terraform validate
if ($LASTEXITCODE -ne 0) {
    throw "Terraform validation failed."
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host " ALL PRE-DEPLOYMENT CHECKS PASSED" -ForegroundColor Green
Write-Host " No Azure resources were created." -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green
