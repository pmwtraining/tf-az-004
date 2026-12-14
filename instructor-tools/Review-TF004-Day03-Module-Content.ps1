Set-Location (Split-Path $PSScriptRoot -Parent)

$ErrorActionPreference = "Stop"

# PMWI TERRAFORM 004 - DAY 03 CONTENT REVIEW
# READ-ONLY: prints source material before any consolidation is designed.

$Modules = @(
    "Day03-Networking-and-Security/10-Virtual-Networks",
    "Day03-Networking-and-Security/11-Subnets",
    "Day03-Networking-and-Security/12-Network-Security-Groups",
    "Day03-Networking-and-Security/13-Network-Security-and-Firewall-Rules",
    "Day03-Networking-and-Security/14-Connecting-VMs-to-Azure-Networks",
    "Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies",
    "Day03-Configuration-Networking-and-Modules/11-Lifecycle-Meta-Arguments"
)

Write-Host "`nPMWI TERRAFORM 004 - DAY 03 CONTENT REVIEW" -ForegroundColor Cyan

if (-not (Test-Path ".git")) {
    throw "FAIL: Not running from the repository root."
}

$Branch = (git branch --show-current).Trim()
if ($LASTEXITCODE -ne 0 -or $Branch -ne "dev") {
    throw "FAIL: Expected Git branch dev; found '$Branch'."
}
Write-Host "PASS: Branch $Branch" -ForegroundColor Green

foreach ($Module in $Modules) {
    if (-not (Test-Path $Module -PathType Container)) {
        Write-Host "`nMISSING MODULE: $Module" -ForegroundColor Yellow
        continue
    }

    Write-Host "`n==================================================" -ForegroundColor Cyan
    Write-Host "MODULE: $Module" -ForegroundColor Cyan
    Write-Host "==================================================" -ForegroundColor Cyan

    Write-Host "`nFILES (including hidden files):" -ForegroundColor Yellow
    Get-ChildItem -LiteralPath $Module -Recurse -Force -File |
        ForEach-Object {
            $Relative = [System.IO.Path]::GetRelativePath((Get-Location).Path, $_.FullName)
            Write-Host $Relative
        }

    foreach ($Name in @("README.md", "SCREENSHOTS.md")) {
        $File = Join-Path $Module $Name
        Write-Host "`n---------------- $Name ----------------" -ForegroundColor Green

        if (Test-Path $File -PathType Leaf) {
            Get-Content -LiteralPath $File
        }
        else {
            Write-Host "NOT PRESENT"
        }
    }
}

Write-Host "`n==================================================" -ForegroundColor Cyan
Write-Host "GIT STATUS (read-only)" -ForegroundColor Cyan
git status --short

Write-Host "`nCONTENT REVIEW COMPLETE - NO FILES CHANGED." -ForegroundColor Green
