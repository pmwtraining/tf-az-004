[CmdletBinding()]
param()

# INSTRUCTOR SCRIPT — safe local Terraform validation for Module 09.
# First executable command: move to and display the canonical repository path.
Set-Location "/usr/csuser/clouddrive/tf-az-004"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"
$TerraformPath = Join-Path (Get-Location) "Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each/terraform"

function Invoke-TerraformCheck {
    param(
        [Parameter(Mandatory = $true)][string]$Label,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )

    Write-Host "`n--- $Label ---" -ForegroundColor Yellow
    & terraform @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "$Label failed with Terraform exit code $LASTEXITCODE. Stop and review the error."
    }
    Write-Host "[PASS] $Label" -ForegroundColor Green
}

Write-Host "`n=== MODULE 09 TERRAFORM VALIDATION ===" -ForegroundColor Cyan

if (-not (Test-Path $TerraformPath -PathType Container)) {
    throw "Terraform directory not found: $TerraformPath"
}
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform CLI is not available in PATH."
}

$VersionOutput = (& terraform version | Out-String)
Write-Host $VersionOutput
if ($LASTEXITCODE -ne 0 -or $VersionOutput -notmatch 'Terraform v1\.12\.2(?:\s|$)') {
    throw "This course requires Terraform CLI 1.12.2 exactly. No Terraform validation was run."
}
Write-Host "[PASS] Terraform CLI is exactly 1.12.2" -ForegroundColor Green

# Formatting check is read-only.
Invoke-TerraformCheck -Label "Terraform formatting check" -Arguments @("-chdir=$TerraformPath", "fmt", "-check", "-recursive")

# Initialize without configuring or accessing a remote backend.
# This downloads the pinned provider and generates .terraform.lock.hcl.
Invoke-TerraformCheck -Label "Terraform init (backend disabled)" -Arguments @("-chdir=$TerraformPath", "init", "-backend=false", "-input=false")

# Validate the configuration locally. No plan, apply, or destroy is run.
Invoke-TerraformCheck -Label "Terraform configuration validation" -Arguments @("-chdir=$TerraformPath", "validate", "-no-color")

$LockFile = Join-Path $TerraformPath ".terraform.lock.hcl"
if (-not (Test-Path $LockFile -PathType Leaf)) {
    throw "Provider lock file was not generated: $LockFile"
}
$LockContent = Get-Content $LockFile -Raw
if ($LockContent -notmatch 'provider "registry\.terraform\.io/hashicorp/azurerm"\s*\{(?s:.*?)version\s*=\s*"4\.74\.0"') {
    throw "The lock file does not select AzureRM 4.74.0. Review it before proceeding."
}
Write-Host "[PASS] .terraform.lock.hcl selects AzureRM 4.74.0" -ForegroundColor Green

Write-Host "`n=== VALIDATION SUMMARY ===" -ForegroundColor Cyan
Write-Host "PASS — formatting, backend-disabled initialization, configuration validation, and provider lock version checks completed." -ForegroundColor Green
Write-Host "Generated lock file: $LockFile"
Write-Host "Review the lock file and git diff before staging."
Write-Host "No Azure resources were created, changed, or destroyed."
Write-Host "No terraform plan, apply, or destroy command was run."
