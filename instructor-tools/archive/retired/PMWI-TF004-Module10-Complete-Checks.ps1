# INSTRUCTOR — Module 10 Complete Pre-Commit Validation
# Checks Module 10 files, Terraform baseline, provider lock, scripts, and Git hygiene.
# This script does NOT stage, commit, push, apply, or destroy anything.

Set-Location "/usr/csuser/clouddrive/tf-az-004"
$ErrorActionPreference = "Stop"

$ModulePath = "Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies"
$TFPath = Join-Path $ModulePath "terraform"
$Readme = Join-Path $ModulePath "README.md"
$Failures = [System.Collections.Generic.List[string]]::new()
$Passes = 0

function Write-Check {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][bool]$Passed,
        [string]$Detail = ""
    )
    if ($Passed) {
        $script:Passes++
        Write-Host "[PASS] $Name $Detail" -ForegroundColor Green
    }
    else {
        $script:Failures.Add($Name)
        Write-Host "[FAIL] $Name $Detail" -ForegroundColor Red
    }
}

Write-Host "`n==================================================" -ForegroundColor Cyan
Write-Host " PMWI TERRAFORM ASSOCIATE 004 — MODULE 10 CHECKS" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "Working directory: $((Get-Location).Path)"

# 1. Required course files
$RequiredFiles = @(
    "$ModulePath/README.md",
    "$ModulePath/SCREENSHOTS.md",
    "$ModulePath/bash/module10-student.sh",
    "$ModulePath/powershell/module10-student.ps1",
    "$ModulePath/powershell/module10-instructor-checks.ps1",
    "$TFPath/versions.tf",
    "$TFPath/provider.tf",
    "$TFPath/variables.tf",
    "$TFPath/main.tf",
    "$TFPath/outputs.tf",
    "$TFPath/terraform.tfvars.example",
    "$TFPath/.terraform.lock.hcl"
)

foreach ($File in $RequiredFiles) {
    Write-Check "Required file: $File" (Test-Path -LiteralPath $File -PathType Leaf)
}

# 2. Terraform executable and exact version
$TerraformCommand = Get-Command terraform -ErrorAction SilentlyContinue
$TerraformBinary = $null
if ($TerraformCommand) {
    $TerraformBinary = $TerraformCommand.Source
    $TerraformVersion = (& $TerraformBinary version -json | ConvertFrom-Json).terraform_version
    Write-Check "Terraform CLI is exactly 1.12.2" ($TerraformVersion -eq "1.12.2") "Found: $TerraformVersion"
}
else {
    Write-Check "Terraform CLI is available on PATH" $false
}

# 3. Read and verify Terraform source files
$VersionsFile = Get-Content -LiteralPath "$TFPath/versions.tf" -Raw
$ProviderFile = Get-Content -LiteralPath "$TFPath/provider.tf" -Raw
$MainFile = Get-Content -LiteralPath "$TFPath/main.tf" -Raw
$AllTerraform = (Get-ChildItem -LiteralPath $TFPath -Filter "*.tf" -File |
    ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"

Write-Check "Terraform required_version pinned to 1.12.2" ($VersionsFile -match 'required_version\s*=\s*"= 1\.12\.2"')
Write-Check "AzureRM source is hashicorp/azurerm" ($VersionsFile -match 'source\s*=\s*"hashicorp/azurerm"')
Write-Check "AzureRM provider pinned to 4.74.0" ($VersionsFile -match 'version\s*=\s*"= 4\.74\.0"')
Write-Check "Provider uses features block" ($ProviderFile -match 'provider\s+"azurerm"\s*\{[\s\S]*?features\s*\{\s*\}')
Write-Check "Provider uses subscription_id variable" ($ProviderFile -match 'subscription_id\s*=\s*var\.subscription_id')
Write-Check "Provider registration is disabled for classroom setup" ($ProviderFile -match 'resource_provider_registrations\s*=\s*"none"')
Write-Check "Student resource group is read as a data source" ($MainFile -match 'data\s+"azurerm_resource_group"\s+"student"')
Write-Check "No resource group is created by this module" ($AllTerraform -notmatch 'resource\s+"azurerm_resource_group"')
Write-Check "No remote backend is configured" ($AllTerraform -notmatch 'backend\s+"azurerm"')
Write-Check "Region is uksouth" ($AllTerraform -match 'uksouth')

# 4. Explicit and implicit dependency teaching content
Write-Check "Explicit depends_on is present" ($MainFile -match 'depends_on\s*=\s*\[')
Write-Check "Subnet reference is present" ($MainFile -match 'subnet_id\s*=\s*azurerm_subnet\.')
Write-Check "README includes dependency graph section" ((Get-Content -LiteralPath $Readme -Raw) -match '(?m)^## Terraform Resource Dependency Graph\s*$')
Write-Check "README includes Mermaid diagram" ((Get-Content -LiteralPath $Readme -Raw) -match '```mermaid')
Write-Check "README states apply/destroy are not required" ((Get-Content -LiteralPath $Readme -Raw) -match 'no `terraform apply` or `terraform destroy`')

# 5. Provider lock file exact version
$LockFile = Get-Content -LiteralPath "$TFPath/.terraform.lock.hcl" -Raw
Write-Check "Lock file contains AzureRM provider" ($LockFile -match 'provider\s+"registry\.terraform\.io/hashicorp/azurerm"')
Write-Check "Lock file selects AzureRM 4.74.0" ($LockFile -match 'version\s*=\s*"4\.74\.0"')

# 6. Safety checks: no student secrets/state/plan files
$ForbiddenPatterns = @(
    "terraform.tfstate",
    "terraform.tfstate.backup",
    "*.tfplan",
    "terraform.tfvars"
)
$ForbiddenFound = @()
foreach ($Pattern in $ForbiddenPatterns) {
    $Found = Get-ChildItem -LiteralPath $ModulePath -Recurse -Force -File -Filter $Pattern -ErrorAction SilentlyContinue
    if ($Found) { $ForbiddenFound += $Found.FullName }
}
Write-Check "No state, plan, or real terraform.tfvars files in module" ($ForbiddenFound.Count -eq 0) ($ForbiddenFound -join "; ")

# 7. PowerShell syntax checks
$PowerShellFiles = @(
    "$ModulePath/powershell/module10-student.ps1",
    "$ModulePath/powershell/module10-instructor-checks.ps1"
)
foreach ($File in $PowerShellFiles) {
    if (Test-Path -LiteralPath $File) {
        $Tokens = $null
        $ParseErrors = $null
        [System.Management.Automation.Language.Parser]::ParseFile(
            (Resolve-Path -LiteralPath $File).Path,
            [ref]$Tokens,
            [ref]$ParseErrors
        ) | Out-Null
        Write-Check "PowerShell syntax: $File" ($ParseErrors.Count -eq 0) (($ParseErrors | ForEach-Object Message) -join "; ")
    }
}

# 8. Bash syntax check, when Bash is available
$BashCommand = Get-Command bash -ErrorAction SilentlyContinue
if ($BashCommand -and (Test-Path -LiteralPath "$ModulePath/bash/module10-student.sh")) {
    & $BashCommand.Source -n "$ModulePath/bash/module10-student.sh"
    Write-Check "Bash syntax: module10-student.sh" ($LASTEXITCODE -eq 0)
}
else {
    Write-Check "Bash syntax check available" $false "Bash or student shell script not found."
}

# 9. Terraform formatting, initialization and validation (no deployment)
if ($TerraformBinary) {
    Push-Location $TFPath
    try {
        & $TerraformBinary fmt -check -recursive
        Write-Check "terraform fmt -check -recursive" ($LASTEXITCODE -eq 0)

        & $TerraformBinary init -backend=false -input=false
        Write-Check "terraform init -backend=false" ($LASTEXITCODE -eq 0)

        if ($LASTEXITCODE -eq 0) {
            & $TerraformBinary validate
            Write-Check "terraform validate" ($LASTEXITCODE -eq 0)
        }
        else {
            Write-Check "terraform validate" $false "Skipped because init failed."
        }
    }
    finally {
        Pop-Location
    }
}

# 10. Git whitespace check and exact status
git diff --check
Write-Check "git diff --check" ($LASTEXITCODE -eq 0)

Write-Host "`n--- Module 10 Git status ---" -ForegroundColor Cyan
git status --short --untracked-files=all

Write-Host "`n==================================================" -ForegroundColor Cyan
Write-Host " RESULTS: $Passes passed; $($Failures.Count) failed" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan

if ($Failures.Count -gt 0) {
    Write-Host "FAILED CHECKS:" -ForegroundColor Red
    $Failures | ForEach-Object { Write-Host " - $_" -ForegroundColor Red }
    Write-Host "`nDo not stage or commit Module 10 until failures are resolved." -ForegroundColor Yellow
    exit 1
}

Write-Host "`nAll Module 10 pre-commit checks passed." -ForegroundColor Green
Write-Host "No files were staged or committed. No Azure resources were deployed or destroyed." -ForegroundColor Green
Write-Host "`nAfter reviewing the output, the intended staging command is:" -ForegroundColor Cyan
Write-Host "git add -- `"$ModulePath/`""
Write-Host "Do not stage the helper scripts in the repository root."
