Set-Location (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)))

$ErrorActionPreference = "Stop"

$RepoRoot = (Get-Location).Path
$TerraformDir = Join-Path $RepoRoot "Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/terraform"

if (-not (Test-Path $TerraformDir)) {
    throw "Terraform directory not found: $TerraformDir"
}

Set-Location $TerraformDir

Write-Host "=== MODULE 12 VALIDATION ===" -ForegroundColor Cyan

terraform version
if ($LASTEXITCODE -ne 0) { throw "Terraform version check failed." }

terraform init -lockfile=readonly
if ($LASTEXITCODE -ne 0) { throw "Terraform init failed." }

terraform fmt -check
if ($LASTEXITCODE -ne 0) { throw "Terraform formatting check failed." }

terraform validate
if ($LASTEXITCODE -ne 0) { throw "Terraform validation failed." }

terraform plan
if ($LASTEXITCODE -ne 0) { throw "Terraform plan failed." }

Write-Host "Module 12 validation completed. No apply or destroy was run." -ForegroundColor Green
