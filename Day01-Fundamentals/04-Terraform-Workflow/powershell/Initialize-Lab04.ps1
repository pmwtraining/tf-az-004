Set-Location (Join-Path $PSScriptRoot "../terraform")
$ErrorActionPreference = "Stop"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Terraform Associate 004 - Lab04" -ForegroundColor Cyan
Write-Host " Terraform Initialization" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ExpectedTerraform = "1.12.2"
$ExpectedProvider = "4.74.0"

# 1. Verify Terraform version
Write-Host "[1/4] Checking Terraform version..."

$VersionOutput = terraform version -json | ConvertFrom-Json

if ($LASTEXITCODE -ne 0 -or $VersionOutput.terraform_version -ne $ExpectedTerraform) {
    throw "Expected Terraform $ExpectedTerraform."
}

Write-Host "PASS: Terraform $ExpectedTerraform" -ForegroundColor Green

# 2. Initialize using the committed lock file
Write-Host "`n[2/4] Initializing Terraform..."

terraform init -lockfile=readonly

if ($LASTEXITCODE -ne 0) {
    throw "Terraform initialization failed."
}

# 3. Verify installed provider
Write-Host "`n[3/4] Verifying AzureRM provider..."

terraform providers

if ($LASTEXITCODE -ne 0) {
    throw "Provider verification failed."
}

$LockFile = ".terraform.lock.hcl"

if (-not (Test-Path $LockFile)) {
    throw ".terraform.lock.hcl is missing."
}

$LockContent = Get-Content $LockFile -Raw

$ProviderPattern = '(?s)provider\s+"registry\.terraform\.io/hashicorp/azurerm"\s*\{.*?version\s*=\s*"' + [regex]::Escape($ExpectedProvider) + '"'

if ($LockContent -notmatch $ProviderPattern) {
    throw "AzureRM provider must be locked to version $ExpectedProvider."
}

Write-Host "PASS: AzureRM provider $ExpectedProvider" -ForegroundColor Green

# 4. Confirm local state configuration
Write-Host "`n[4/4] Checking backend configuration..."

$TerraformFiles = Get-ChildItem -Path . -Filter "*.tf" -File
$BackendConfiguration = $false

foreach ($File in $TerraformFiles) {
    if ((Get-Content $File.FullName -Raw) -match 'backend\s+"') {
        $BackendConfiguration = $true
        break
    }
}

if ($BackendConfiguration) {
    throw "Unexpected backend configuration found. Lab04 must use local Terraform state."
}

Write-Host "PASS: No remote backend configured" -ForegroundColor Green

Write-Host "`n========================================" -ForegroundColor Green
Write-Host " INITIALIZATION COMPLETED SUCCESSFULLY" -ForegroundColor Green
Write-Host " Terraform state remains local." -ForegroundColor Green
Write-Host " No Azure resources were created." -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green
