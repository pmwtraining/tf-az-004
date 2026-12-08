Set-Location (Split-Path $PSScriptRoot -Parent)

$ErrorActionPreference = "Stop"

# PMWI TERRAFORM 004 - DAY 03 CONSOLIDATION PREFLIGHT
# READ-ONLY: this script does not move, create, overwrite or delete repository files.

$ExpectedBranch = "dev"
$SourceRoot = "Day03-Networking-and-Security"
$TargetRoot = "Day03-Configuration-Networking-and-Modules"

$Mappings = @(
    @{ Source = "10-Virtual-Networks"; Target = "12-Virtual-Networks-and-Subnets" },
    @{ Source = "11-Subnets"; Target = "12-Virtual-Networks-and-Subnets" },
    @{ Source = "12-Network-Security-Groups"; Target = "13-Network-Security-Groups-and-Firewall-Rules" },
    @{ Source = "13-Network-Security-and-Firewall-Rules"; Target = "13-Network-Security-Groups-and-Firewall-Rules" },
    @{ Source = "14-Connecting-VMs-to-Azure-Networks"; Target = "14-Connecting-VMs-to-Azure-Networks" }
)

Write-Host "`nPMWI TERRAFORM 004 - DAY 03 PREFLIGHT" -ForegroundColor Cyan

if (-not (Test-Path ".git")) {
    throw "FAIL: Not running from the Terraform repository."
}

$Branch = (git branch --show-current).Trim()
if ($LASTEXITCODE -ne 0) {
    throw "FAIL: Unable to determine the current Git branch."
}
if ($Branch -ne $ExpectedBranch) {
    throw "FAIL: Expected branch '$ExpectedBranch'; found '$Branch'."
}
Write-Host "PASS: Git branch is $Branch" -ForegroundColor Green

$GitStatus = @(git status --short)
if ($LASTEXITCODE -ne 0) {
    throw "FAIL: Unable to read Git working-tree status."
}

Write-Host "`nCURRENT GIT STATUS:" -ForegroundColor Cyan
if ($GitStatus.Count -eq 0) {
    Write-Host "Working tree clean."
}
else {
    $GitStatus | ForEach-Object { Write-Host $_ -ForegroundColor Yellow }
    Write-Host "Existing changes will be preserved." -ForegroundColor Yellow
}

foreach ($Directory in @($SourceRoot, $TargetRoot)) {
    if (-not (Test-Path $Directory -PathType Container)) {
        throw "FAIL: Required directory missing: $Directory"
    }
}

foreach ($Module in @("10-Resource-Dependencies", "11-Lifecycle-Meta-Arguments")) {
    $Path = Join-Path $TargetRoot $Module
    if (-not (Test-Path $Path -PathType Container)) {
        throw "FAIL: Completed module missing: $Path"
    }
    Write-Host "PASS: Existing module preserved: $Module" -ForegroundColor Green
}

Write-Host "`nPROPOSED CONSOLIDATION:" -ForegroundColor Cyan
foreach ($Mapping in $Mappings) {
    $Source = Join-Path $SourceRoot $Mapping.Source
    $Target = Join-Path $TargetRoot $Mapping.Target

    if (-not (Test-Path $Source -PathType Container)) {
        throw "FAIL: Source module missing: $Source"
    }

    Write-Host "`nSOURCE:      $Source"
    Write-Host "DESTINATION: $Target"

    if (Test-Path $Target -PathType Container) {
        Write-Host "Destination already exists - merge review required." -ForegroundColor Yellow
    }
    else {
        Write-Host "Destination does not yet exist." -ForegroundColor Green
    }

    $SourceFiles = @(Get-ChildItem -LiteralPath $Source -Recurse -File -ErrorAction Stop)
    Write-Host "Source files found: $($SourceFiles.Count)"
}

Write-Host "`nMODULE 12+ ENVIRONMENT STANDARD" -ForegroundColor Cyan
Write-Host "Azure region : Norway West (norwaywest)"
Write-Host "VM size      : Standard DSv5 series"
Write-Host "Student notice: Must appear prominently at the beginning of every lab."

Write-Host "`nINSTRUCTOR AUDIT SCRIPTS:" -ForegroundColor Cyan
foreach ($File in @(
    "instructor-tools/Test-TF004-Labs.ps1",
    "instructor-tools/Test-TF004-Repository.ps1"
)) {
    if (Test-Path $File -PathType Leaf) {
        Write-Host "PRESENT - will not be modified: $File" -ForegroundColor Green
    }
    else {
        Write-Host "Not present at expected path: $File" -ForegroundColor Yellow
    }
}

Write-Host "`nPREFLIGHT COMPLETE" -ForegroundColor Green
Write-Host @"

READ-ONLY PREFLIGHT ONLY.

No repository files were moved, created, overwritten or deleted.
No backup was created. No Terraform commands were run.
No Git commit or push was performed.

The consolidation, backup and documentation updates require a separate
execution step after the proposed mapping has been reviewed and approved.
"@
