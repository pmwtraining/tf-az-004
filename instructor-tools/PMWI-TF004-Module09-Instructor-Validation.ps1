# INSTRUCTOR SCRIPT — PMWI Terraform Associate 004 — Module 09 validation
# Read-only validation of the existing Module 09 Terraform configuration.
# No Azure deployment, plan, apply, or destroy operations are performed.
# The provider lock file is treated as read-only.

# First executable command: set the canonical repository working directory.
Set-Location -LiteralPath "$HOME/clouddrive/tf-az-004"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"

$RepoRoot = (Get-Location).Path
$ExpectedRepo = Join-Path $HOME "clouddrive/tf-az-004"
$LabRelative = "Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each"
$TerraformPath = Join-Path $RepoRoot (Join-Path $LabRelative "terraform")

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

Write-Host "`n=== MODULE 09 INSTRUCTOR VALIDATION ===" -ForegroundColor Cyan

if ($RepoRoot -ne $ExpectedRepo) {
    throw "Unexpected repository path. Expected '$ExpectedRepo'; found '$RepoRoot'."
}
if (-not (Test-Path (Join-Path $RepoRoot ".git") -PathType Container)) {
    throw "The working directory is not the expected Git repository."
}
if (-not (Test-Path $TerraformPath -PathType Container)) {
    throw "Module 09 Terraform directory not found: $TerraformPath"
}
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform CLI is not available in PATH."
}

$VersionOutput = (& terraform version | Out-String)
if ($LASTEXITCODE -ne 0) {
    throw "Unable to obtain Terraform CLI version."
}
Write-Host $VersionOutput
if ($VersionOutput -notmatch '(?m)^Terraform v1\.12\.2(?:\s|$)') {
    throw "This course requires Terraform CLI 1.12.2 exactly. No Terraform validation was run."
}
Write-Host "[PASS] Terraform CLI is exactly 1.12.2" -ForegroundColor Green

$VersionsFile = Join-Path $TerraformPath "versions.tf"
$LockFile = Join-Path $TerraformPath ".terraform.lock.hcl"

if (-not (Test-Path $VersionsFile -PathType Leaf)) {
    throw "Missing required file: $VersionsFile"
}
if (-not (Test-Path $LockFile -PathType Leaf)) {
    throw "The committed provider lock file is missing: $LockFile. Generate and review it separately before running this read-only validator."
}

$VersionsContent = Get-Content $VersionsFile -Raw
if ($VersionsContent -notmatch 'required_version\s*=\s*"= 1\.12\.2"') {
    throw "versions.tf does not pin Terraform CLI exactly to 1.12.2."
}
if ($VersionsContent -notmatch 'version\s*=\s*"= 4\.74\.0"') {
    throw "versions.tf does not pin AzureRM exactly to 4.74.0."
}
Write-Host "[PASS] versions.tf pins Terraform 1.12.2 and AzureRM 4.74.0" -ForegroundColor Green

$LockContent = Get-Content $LockFile -Raw
if ($LockContent -notmatch 'provider "registry\.terraform\.io/hashicorp/azurerm"\s*\{(?s:.*?)version\s*=\s*"4\.74\.0"') {
    throw "The provider lock file does not select AzureRM 4.74.0."
}
Write-Host "[PASS] Existing lock file selects AzureRM 4.74.0" -ForegroundColor Green

# Formatting check is non-mutating.
Invoke-TerraformCheck -Label "Terraform formatting check" -Arguments @(
    "-chdir=$TerraformPath", "fmt", "-check", "-recursive"
)

# Backend is explicitly disabled and the existing lock file is read-only.
# This may download the pinned provider into the local .terraform directory.
Invoke-TerraformCheck -Label "Terraform init (backend disabled; lock file read-only)" -Arguments @(
    "-chdir=$TerraformPath", "init", "-backend=false", "-input=false", "-lockfile=readonly"
)

Invoke-TerraformCheck -Label "Terraform configuration validation" -Arguments @(
    "-chdir=$TerraformPath", "validate", "-no-color"
)

Write-Host "`n=== VALIDATION SUMMARY ===" -ForegroundColor Cyan
Write-Host "PASS — Terraform version, version constraints, existing lock file, formatting, backend-disabled initialization, and configuration validation." -ForegroundColor Green
Write-Host "Working directory: $TerraformPath"
Write-Host "The existing .terraform.lock.hcl was not permitted to change."
Write-Host "No Terraform plan, apply, or destroy command was run."
Write-Host "No Azure resources were created, changed, or destroyed."
Write-Host "Review git status and git diff after validation."
