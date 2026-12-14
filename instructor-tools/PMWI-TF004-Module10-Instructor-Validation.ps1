# INSTRUCTOR SCRIPT — read-only Module 10 validation
# First executable command: set and display the repository working directory.
Set-Location -LiteralPath "$HOME/clouddrive/tf-az-004"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"
$ModulePath = Join-Path (Get-Location) "Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies"
$TerraformPath = Join-Path $ModulePath "terraform"
$Failures = [System.Collections.Generic.List[string]]::new()
$Passes = 0

function Check {
    param([string]$Name, [bool]$Condition)
    if ($Condition) {
        $script:Passes++
        Write-Host "PASS  $Name" -ForegroundColor Green
    } else {
        $script:Failures.Add($Name)
        Write-Host "FAIL  $Name" -ForegroundColor Red
    }
}

Write-Host "`n=== MODULE 10 READ-ONLY VALIDATION ===" -ForegroundColor Cyan
Check "Module 10 Terraform directory exists" (Test-Path $TerraformPath -PathType Container)

if (Test-Path $TerraformPath -PathType Container) {
    $Versions = Get-Content (Join-Path $TerraformPath "versions.tf") -Raw
    $Provider = Get-Content (Join-Path $TerraformPath "provider.tf") -Raw
    $Main = Get-Content (Join-Path $TerraformPath "main.tf") -Raw
    $Vars = Get-Content (Join-Path $TerraformPath "variables.tf") -Raw

    Check "Terraform CLI is 1.12.2" ((terraform version -json | ConvertFrom-Json).terraform_version -eq "1.12.2")
    Check "Terraform constraint pins 1.12.2" ($Versions -match 'required_version\s*=\s*"= 1\.12\.2"')
    Check "AzureRM provider pins 4.74.0" ($Versions -match 'version\s*=\s*"= 4\.74\.0"')
    Check "AzureRM provider source is hashicorp/azurerm" ($Versions -match 'source\s*=\s*"hashicorp/azurerm"')
    Check "Provider registration is disabled" ($Provider -match 'resource_provider_registrations\s*=\s*"none"')
    Check "Student resource group is read as data" ($Main -match 'data\s+"azurerm_resource_group"')
    Check "No resource group is created" ($Main -notmatch 'resource\s+"azurerm_resource_group"')
    Check "No AzureRM remote backend is configured" ($Versions -notmatch 'backend\s+"azurerm"')
    Check "UK South is the configured location default" ($Vars -match 'default\s*=\s*"uksouth"')
    Check "VNet uses var.location" ($Main -match 'resource\s+"azurerm_virtual_network"[\s\S]*?location\s*=\s*var\.location')
    Check "NSG uses var.location" ($Main -match 'resource\s+"azurerm_network_security_group"[\s\S]*?location\s*=\s*var\.location')
    Check "NIC uses var.location" ($Main -match 'resource\s+"azurerm_network_interface"[\s\S]*?location\s*=\s*var\.location')
    Check "Explicit depends_on is present" ($Main -match 'depends_on\s*=')
    Check "Provider lock file exists" (Test-Path (Join-Path $TerraformPath ".terraform.lock.hcl"))
    Check "No state file is committed in module" (-not (Get-ChildItem $ModulePath -Filter "terraform.tfstate*" -Recurse -File -ErrorAction SilentlyContinue))
    Check "No saved plan file is committed in module" (-not (Get-ChildItem $ModulePath -Filter "*.tfplan" -Recurse -File -ErrorAction SilentlyContinue))
        $RelativeTfvarsPath = "Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/terraform/terraform.tfvars"
    & git -C (Get-Location).Path ls-files --error-unmatch -- $RelativeTfvarsPath *> $null
    $TrackedTfvars = ($LASTEXITCODE -eq 0)
    Check "No real terraform.tfvars is committed" (-not $TrackedTfvars)

    $ScreenshotDir = Join-Path $ModulePath "screenshots"
    $ExpectedScreenshots = 1..8 | ForEach-Object { "M10-{0:D2}-" -f $_ }
    $ScreenshotFiles = @(Get-ChildItem $ScreenshotDir -File -ErrorAction SilentlyContinue)
    foreach ($prefix in $ExpectedScreenshots) {
        Check "Screenshot evidence $prefix exists" ([bool]($ScreenshotFiles | Where-Object Name -Like "$prefix*"))
    }

    $Terraform = Get-Command terraform -ErrorAction SilentlyContinue
    if ($Terraform) {
        & terraform "-chdir=$TerraformPath" fmt -check -recursive
        Check "terraform fmt -check" ($LASTEXITCODE -eq 0)

        & terraform "-chdir=$TerraformPath" init -backend=false -input=false -lockfile=readonly
        Check "terraform init -backend=false" ($LASTEXITCODE -eq 0)

        & terraform "-chdir=$TerraformPath" validate
        Check "terraform validate" ($LASTEXITCODE -eq 0)
    } else {
        Check "Terraform CLI available" $false
    }
}

Write-Host "`n=== VALIDATION SUMMARY ===" -ForegroundColor Cyan
Write-Host "Passed: $Passes"
Write-Host "Failed: $($Failures.Count)"
if ($Failures.Count -gt 0) {
    $Failures | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
    throw "Module 10 validation failed. Review the failures above."
}
Write-Host "Module 10 validation completed successfully." -ForegroundColor Green
Write-Host "READ-ONLY: no Azure deployment, update, or deletion was performed."
