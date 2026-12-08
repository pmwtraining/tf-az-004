param(
    [string]$RequiredTerraform = "1.12.2",
    [string]$RequiredAzureRM = "4.74.0"
)

Set-Location (Split-Path $PSScriptRoot -Parent)


$ErrorActionPreference = "Continue"

$RepoRoot = (git rev-parse --show-toplevel).Trim()
$ModuleRoot = Join-Path $RepoRoot "Day01-Fundamentals"

$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$EvidenceDirectory = Join-Path $RepoRoot "_evidence"

New-Item -ItemType Directory -Path $EvidenceDirectory -Force |
    Out-Null

$ReportFile = Join-Path $EvidenceDirectory "TF004-Lab-Validation-$Timestamp.txt"
$CsvFile = Join-Path $EvidenceDirectory "TF004-Lab-Validation-$Timestamp.csv"

$Results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param(
        [string]$Module,
        [string]$Check,
        [string]$Status,
        [string]$Details
    )

    $Results.Add([PSCustomObject]@{
        Module  = $Module
        Check   = $Check
        Status  = $Status
        Details = $Details
    })

    $Colour = switch ($Status) {
        "PASS"    { "Green" }
        "FAIL"    { "Red" }
        "WARNING" { "Yellow" }
        default   { "Cyan" }
    }

    Write-Host "[$Status] $Module : $Check" -ForegroundColor $Colour
    Write-Host "       $Details"
}

Write-Host ""
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host " PMWI TERRAFORM ASSOCIATE 004 - VALIDATION" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan

Write-Host "Repository : $RepoRoot"
Write-Host "Terraform  : $RequiredTerraform"
Write-Host "AzureRM    : $RequiredAzureRM"

# ---------------------------------------------------------
# TERRAFORM CLI VERSION
# ---------------------------------------------------------

$VersionOutput = & terraform version 2>&1
$TerraformVersion = $null

if (($VersionOutput -join "`n") -match 'Terraform v(\d+\.\d+\.\d+)') {
    $TerraformVersion = $Matches[1]
}

if ($TerraformVersion -eq $RequiredTerraform) {
    Add-Result "Environment" "Terraform CLI" "PASS" $TerraformVersion
}
else {
    Add-Result "Environment" "Terraform CLI" "FAIL" `
        "Expected $RequiredTerraform; found $TerraformVersion"
}

# ---------------------------------------------------------
# MODULE DISCOVERY
# ---------------------------------------------------------

$Modules = @(
    Get-ChildItem $ModuleRoot -Directory |
    Where-Object { $_.Name -match '^\d{2}-' } |
    Sort-Object Name
)

if ($Modules.Count -eq 0) {
    throw "No numbered Day01 modules found."
}

Write-Host "`nDiscovered $($Modules.Count) modules." -ForegroundColor Cyan

# ---------------------------------------------------------
# MODULE VALIDATION
# ---------------------------------------------------------

foreach ($Module in $Modules) {

    $ModuleName = $Module.Name
    $TerraformDirectory = Join-Path $Module.FullName "terraform"

    Write-Host ""
    Write-Host "==================================================" -ForegroundColor Cyan
    Write-Host $ModuleName -ForegroundColor Yellow
    Write-Host "==================================================" -ForegroundColor Cyan

    # README

    if (Test-Path (Join-Path $Module.FullName "README.md")) {
        Add-Result $ModuleName "README" "PASS" "README.md exists"
    }
    else {
        Add-Result $ModuleName "README" "FAIL" "README.md missing"
    }

    # Bash directory

    $BashDirectory = Join-Path $Module.FullName "bash"

    if (Test-Path $BashDirectory) {
        $BashFiles = @(Get-ChildItem $BashDirectory -File -Recurse)
        Add-Result $ModuleName "Bash Directory" "INFO" `
            "$($BashFiles.Count) files found"
    }
    else {
        Add-Result $ModuleName "Bash Directory" "WARNING" "Directory missing"
    }

    # PowerShell directory

    $PSDirectory = Join-Path $Module.FullName "powershell"

    if (Test-Path $PSDirectory) {
        $PSFiles = @(Get-ChildItem $PSDirectory -File -Recurse)
        Add-Result $ModuleName "PowerShell Directory" "INFO" `
            "$($PSFiles.Count) files found"
    }
    else {
        Add-Result $ModuleName "PowerShell Directory" "WARNING" "Directory missing"
    }

    if (-not (Test-Path $TerraformDirectory)) {
        Add-Result $ModuleName "Terraform Directory" "FAIL" "Directory missing"
        continue
    }

    $TFFiles = @(Get-ChildItem $TerraformDirectory -Filter "*.tf" -File)

    if ($TFFiles.Count -eq 0) {
        Add-Result $ModuleName "Terraform Files" "FAIL" "No .tf files found"
        continue
    }

    Add-Result $ModuleName "Terraform Files" "PASS" `
        "$($TFFiles.Count) configuration files found"

    $TFContent = (
        Get-Content $TFFiles.FullName -Raw
    ) -join "`n"

    # -----------------------------------------------------
    # TERRAFORM VERSION CONSTRAINT
    # -----------------------------------------------------

    if ($TFContent -match 'required_version\s*=\s*"([^"]+)"') {

        $FoundTerraformConstraint = $Matches[1]

        if ($FoundTerraformConstraint -eq "= $RequiredTerraform") {
            Add-Result $ModuleName "Terraform Constraint" "PASS" `
                $FoundTerraformConstraint
        }
        else {
            Add-Result $ModuleName "Terraform Constraint" "FAIL" `
                "Expected = $RequiredTerraform; found $FoundTerraformConstraint"
        }
    }
    else {
        Add-Result $ModuleName "Terraform Constraint" "FAIL" `
            "required_version not found"
    }

    # -----------------------------------------------------
    # AZURERM PROVIDER CONSTRAINT
    # -----------------------------------------------------

    $ProviderVersion = $null

    if ($TFContent -match '(?s)azurerm\s*=\s*\{(?<body>.*?)\}') {

        $ProviderBlock = $Matches['body']

        if ($ProviderBlock -match 'version\s*=\s*"([^"]+)"') {
            $ProviderVersion = $Matches[1]
        }
    }

    if ($ProviderVersion -eq "= $RequiredAzureRM") {
        Add-Result $ModuleName "AzureRM Constraint" "PASS" $ProviderVersion
    }
    elseif ($ProviderVersion) {
        Add-Result $ModuleName "AzureRM Constraint" "FAIL" `
            "Expected = $RequiredAzureRM; found $ProviderVersion"
    }
    else {
        Add-Result $ModuleName "AzureRM Constraint" "FAIL" `
            "AzureRM version constraint not found"
    }

    # -----------------------------------------------------
    # PROVIDER LOCK FILE
    # -----------------------------------------------------

    $LockFile = Join-Path $TerraformDirectory ".terraform.lock.hcl"

    if (-not (Test-Path $LockFile)) {
        Add-Result $ModuleName "Provider Lock File" "FAIL" "Lock file missing"
        continue
    }

    Add-Result $ModuleName "Provider Lock File" "PASS" "Lock file exists"

    $LockContent = Get-Content $LockFile -Raw
    $LockedVersion = $null

    if ($LockContent -match '(?s)provider\s+"registry\.terraform\.io/hashicorp/azurerm"\s*\{(?<body>.*?)\}') {

        $AzureRMLockBlock = $Matches['body']

        if ($AzureRMLockBlock -match 'version\s*=\s*"([^"]+)"') {
            $LockedVersion = $Matches[1]
        }
    }

    if ($LockedVersion -eq $RequiredAzureRM) {
        Add-Result $ModuleName "AzureRM Locked Version" "PASS" $LockedVersion
    }
    else {
        Add-Result $ModuleName "AzureRM Locked Version" "FAIL" `
            "Expected $RequiredAzureRM; found $LockedVersion"
    }

    # -----------------------------------------------------
    # GIT TRACKING
    # -----------------------------------------------------

    $RelativeLockPath = [System.IO.Path]::GetRelativePath(
        $RepoRoot,
        $LockFile
    ).Replace("\", "/")

    Push-Location $RepoRoot

    & git ls-files --error-unmatch -- $RelativeLockPath 2>$null |
        Out-Null

    $GitExitCode = $LASTEXITCODE

    Pop-Location

    if ($GitExitCode -eq 0) {
        Add-Result $ModuleName "Lock File Git Tracking" "PASS" `
            "Lock file tracked by Git"
    }
    else {
        Add-Result $ModuleName "Lock File Git Tracking" "WARNING" `
            "Lock file exists locally but is not tracked by Git"
    }

    # -----------------------------------------------------
    # TERRAFORM INIT AND VALIDATE
    # -----------------------------------------------------

    Push-Location $TerraformDirectory

    try {

        Write-Host "`nRunning terraform init..." -ForegroundColor Cyan

        & terraform init -input=false -lockfile=readonly
        $InitExitCode = $LASTEXITCODE

        if ($InitExitCode -eq 0) {

            Add-Result $ModuleName "Terraform Init" "PASS" `
                "Initialization successful"

            Write-Host "`nRunning terraform validate..." -ForegroundColor Cyan

            & terraform validate -no-color
            $ValidateExitCode = $LASTEXITCODE

            if ($ValidateExitCode -eq 0) {
                Add-Result $ModuleName "Terraform Validate" "PASS" `
                    "Configuration is valid"
            }
            else {
                Add-Result $ModuleName "Terraform Validate" "FAIL" `
                    "Exit code $ValidateExitCode"
            }
        }
        else {
            Add-Result $ModuleName "Terraform Init" "FAIL" `
                "Exit code $InitExitCode"
        }
    }
    finally {
        Pop-Location
    }
}

# ---------------------------------------------------------
# SUMMARY
# ---------------------------------------------------------

$PassCount = @($Results | Where-Object Status -eq "PASS").Count
$FailCount = @($Results | Where-Object Status -eq "FAIL").Count
$WarningCount = @($Results | Where-Object Status -eq "WARNING").Count
$InfoCount = @($Results | Where-Object Status -eq "INFO").Count

if ($FailCount -gt 0) {
    $OverallResult = "FAIL"
}
elseif ($WarningCount -gt 0) {
    $OverallResult = "REVIEW"
}
else {
    $OverallResult = "PASS"
}

Write-Host ""
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host " TF004 VALIDATION SUMMARY" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan

Write-Host "PASS    : $PassCount" -ForegroundColor Green
Write-Host "FAIL    : $FailCount" -ForegroundColor Red
Write-Host "WARNING : $WarningCount" -ForegroundColor Yellow
Write-Host "INFO    : $InfoCount" -ForegroundColor Cyan
Write-Host "RESULT  : $OverallResult" -ForegroundColor Yellow

# ---------------------------------------------------------
# SAVE EVIDENCE
# ---------------------------------------------------------

$ReportHeader = @"
PMWI TERRAFORM ASSOCIATE 004
LAB VALIDATION REPORT

Date       : $(Get-Date)
Repository : $RepoRoot
Terraform  : $RequiredTerraform
AzureRM    : $RequiredAzureRM

PASS       : $PassCount
FAIL       : $FailCount
WARNING    : $WarningCount
INFO       : $InfoCount

OVERALL    : $OverallResult

==================================================
DETAILED RESULTS
==================================================

"@

$ReportHeader | Set-Content -Path $ReportFile

$Results |
    Format-Table -AutoSize |
    Out-String |
    Add-Content -Path $ReportFile

$Results | Export-Csv -Path $CsvFile -NoTypeInformation

Write-Host ""
Write-Host "Reports saved:" -ForegroundColor Cyan
Write-Host $ReportFile
Write-Host $CsvFile
Write-Host "`nValidation complete." -ForegroundColor Green
