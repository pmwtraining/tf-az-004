# INSTRUCTOR SCRIPT — Module 10 validation
# FIRST EXECUTABLE COMMAND: enter the canonical course repository.
Set-Location "/usr/csuser/clouddrive/tf-az-004"

$ErrorActionPreference = "Stop"
$TFPath = "/usr/csuser/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/terraform"
$TerraformCommand = Get-Command terraform -ErrorAction Stop
$TerraformBinary = $TerraformCommand.Source
$TerraformVersion = (& $TerraformBinary version -json | ConvertFrom-Json).terraform_version
if ($TerraformVersion -ne "1.12.2") {
    throw "Incorrect Terraform version: $TerraformVersion. Required: 1.12.2"
}
Write-Host "Working directory: $((Get-Location).Path)" -ForegroundColor Green
if (-not (Test-Path $TFPath)) { throw "Module 10 Terraform directory missing." }
if (-not (Test-Path $TerraformBinary)) { throw "Terraform 1.12.2 binary not found: $TerraformBinary" }

$Checks = @(
    @{ Name = "Terraform 1.12.2 and AzureRM 4.74.0 pinned"; Test = {
        $v = Get-Content (Join-Path $TFPath "versions.tf") -Raw
        $v.Contains('required_version = "= 1.12.2"') -and $v.Contains('version = "= 4.74.0"')
    }},
    @{ Name = "Provider registration setting present"; Test = {
        (Get-Content (Join-Path $TFPath "provider.tf") -Raw).Contains('resource_provider_registrations = "none"')
    }},
    @{ Name = "Explicit dependency present"; Test = {
        $m = Get-Content (Join-Path $TFPath "main.tf") -Raw
        $m.Contains('depends_on = [') -and $m.Contains('azurerm_subnet_network_security_group_association.lab')
    }},
    @{ Name = "Student resource group read as data source"; Test = {
        (Get-Content (Join-Path $TFPath "main.tf") -Raw).Contains('data "azurerm_resource_group" "student"')
    }},
    @{ Name = "No resource group creation"; Test = {
        -not (Get-Content (Join-Path $TFPath "main.tf") -Raw).Contains('resource "azurerm_resource_group"')
    }},
    @{ Name = "No remote backend"; Test = {
        -not (Get-Content (Join-Path $TFPath "versions.tf") -Raw).Contains('backend "')
    }}
)
$Passed = 0
foreach ($Check in $Checks) {
    if (& $Check.Test) { Write-Host "PASS: $($Check.Name)" -ForegroundColor Green; $Passed++ }
    else { Write-Host "FAIL: $($Check.Name)" -ForegroundColor Red }
}
Write-Host "`n--- Terraform validation ---" -ForegroundColor Cyan
& $TerraformBinary version
Push-Location $TFPath
try {
    & $TerraformBinary fmt -check -recursive
    if ($LASTEXITCODE -ne 0) { throw "Terraform fmt check failed." }

    & $TerraformBinary init -backend=false
    if ($LASTEXITCODE -ne 0) { throw "Terraform init failed." }

    & $TerraformBinary validate
    if ($LASTEXITCODE -ne 0) { throw "Terraform validate failed." }
}
finally {
    Pop-Location
}
Write-Host "`nStatic checks: $Passed / $($Checks.Count) passed" -ForegroundColor Cyan
if ($Passed -ne $Checks.Count) { throw "One or more static checks failed." }
Write-Host "Module 10 checks completed. No Azure resources were deployed." -ForegroundColor Green
