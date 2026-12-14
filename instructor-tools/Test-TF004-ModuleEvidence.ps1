[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ModulePath
)

# PMWI Terraform Associate 004 - screenshot evidence audit.
# Supports existing checklist IDs such as M14-01 even when filenames
# are not explicitly written in SCREENSHOTS.md.
# Set-Location is deliberately the first executable command.

Set-Location (Split-Path -Parent $PSScriptRoot)

$ErrorActionPreference = "Stop"
$repoRoot = (Get-Location).Path

if ([System.IO.Path]::IsPathRooted($ModulePath)) {
    $moduleRoot = [System.IO.Path]::GetFullPath($ModulePath)
}
else {
    $moduleRoot = [System.IO.Path]::GetFullPath((Join-Path $repoRoot $ModulePath))
}

if (-not (Test-Path -LiteralPath $moduleRoot -PathType Container)) {
    throw "Module directory not found: $moduleRoot"
}

$moduleName = Split-Path -Leaf $moduleRoot
$checklistPath = Join-Path $moduleRoot "SCREENSHOTS.md"
$evidenceDir = Join-Path $moduleRoot "evidence"
$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$reportDir = Join-Path $repoRoot "_evidence"
$reportPath = Join-Path $reportDir "Screenshot-Audit-$moduleName-$timestamp.txt"

New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
if (-not (Test-Path -LiteralPath $evidenceDir -PathType Container)) {
    New-Item -ItemType Directory -Path $evidenceDir -Force | Out-Null
}

$report = [System.Collections.Generic.List[string]]::new()
$report.Add("PMWI TERRAFORM ASSOCIATE 004 - SCREENSHOT EVIDENCE AUDIT")
$report.Add("Date       : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')")
$report.Add("Repository : $repoRoot")
$report.Add("Module     : $moduleName")
$report.Add("Module path: $moduleRoot")
$report.Add("Evidence   : $evidenceDir")
$report.Add("")

if (-not (Test-Path -LiteralPath $checklistPath -PathType Leaf)) {
    $report.Add("FAIL: SCREENSHOTS.md is missing.")
    $report | Set-Content -LiteralPath $reportPath -Encoding utf8
    $report | ForEach-Object { Write-Host $_ -ForegroundColor Red }
    Write-Host "Report: $reportPath" -ForegroundColor Yellow
    return
}

$checklist = Get-Content -LiteralPath $checklistPath -Raw

# Recognise IDs in Markdown tables/headings and explicit PNG filenames.
$ids = @(
    [regex]::Matches($checklist, '(?i)\bM\d{2}-\d{2}\b') |
        ForEach-Object { $_.Value.ToUpperInvariant() } |
        Sort-Object -Unique
)
$explicitFiles = @(
    [regex]::Matches($checklist, '(?i)\bM\d{2}-\d{2}-[A-Za-z0-9_-]+\.png\b') |
        ForEach-Object { $_.Value } |
        Sort-Object -Unique
)

$report.Add("CHECKLIST")
$report.Add("----------")
$report.Add("Screenshot IDs found: $($ids.Count)")
$report.Add("Explicit filenames found: $($explicitFiles.Count)")
$report.Add("")

if ($ids.Count -eq 0 -and $explicitFiles.Count -eq 0) {
    $report.Add("FAIL: No screenshot IDs or PNG filenames found in SCREENSHOTS.md.")
    $report.Add("Use IDs such as M14-01 in the checklist.")
}
else {
    $pngFiles = @(
        Get-ChildItem -LiteralPath $evidenceDir -File -Filter "*.png" -ErrorAction SilentlyContinue
    )
    $missing = [System.Collections.Generic.List[string]]::new()
    $present = [System.Collections.Generic.List[string]]::new()

    foreach ($id in $ids) {
        $matches = @($pngFiles | Where-Object { $_.BaseName -match ("(?i)^" + [regex]::Escape($id) + "($|-|_)") })
        if ($matches.Count -gt 0) {
            foreach ($match in $matches) {
                $present.Add("$id -> $($match.Name)")
            }
        }
        else {
            $missing.Add($id)
        }
    }

    # Explicit filename entries are also checked exactly, unless already covered by ID.
    foreach ($file in $explicitFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $evidenceDir $file) -PathType Leaf)) {
            $id = ([regex]::Match($file, '(?i)^M\d{2}-\d{2}')).Value.ToUpperInvariant()
            if ($id -and $id -notin $missing) { $missing.Add($id) }
        }
    }

    $report.Add("PRESENT: $($present.Count)")
    foreach ($item in $present) { $report.Add("  PASS  $item") }
    $report.Add("")
    $report.Add("MISSING SCREENSHOT IDS: $($missing.Count)")

    foreach ($id in $missing) {
        $report.Add("")
        $report.Add("  TODO: $id")
        $line = ($checklist -split "`r?`n" | Where-Object { $_ -match [regex]::Escape($id) } | Select-Object -First 1)
        if ($line) {
            $report.Add("  Checklist entry:")
            $report.Add("    $line")
        }

        $report.Add("  Capture instructions:")
        $report.Add("    1. Follow the evidence description and learning outcome in SCREENSHOTS.md.")
        $report.Add("    2. Run the associated command(s) documented for that evidence item.")
        $report.Add("    3. Make the relevant command output/resource details visible.")
        $report.Add("    4. On Windows, press Win+Shift+S to capture the terminal or portal.")
        $report.Add("    5. Save as: $id-descriptive-name.png")
        $report.Add("       Folder: $evidenceDir")
    }

    $unlisted = @(
        $pngFiles | Where-Object {
            $base = $_.BaseName
            $base -notmatch '(?i)^M\d{2}-\d{2}($|-|_)' -or
            ([regex]::Match($base, '(?i)^M\d{2}-\d{2}').Value.ToUpperInvariant() -notin $ids)
        }
    )

    $report.Add("")
    $report.Add("UNLISTED PNG FILES: $($unlisted.Count)")
    foreach ($file in $unlisted) { $report.Add("  REVIEW  $($file.Name)") }

    $report.Add("")
    if ($missing.Count -eq 0) {
        $report.Add("RESULT: PASS - all screenshot IDs have matching evidence files.")
    }
    else {
        $report.Add("RESULT: ACTION REQUIRED - $($missing.Count) screenshot item(s) are missing.")
    }
}

$report | Set-Content -LiteralPath $reportPath -Encoding utf8

Write-Host "`nPMWI TF004 SCREENSHOT AUDIT" -ForegroundColor Cyan
Write-Host "Module : $moduleName"
Write-Host "Report : $reportPath" -ForegroundColor Yellow
Write-Host ""
foreach ($line in $report) {
    if ($line -like "RESULT: PASS*") { Write-Host $line -ForegroundColor Green }
    elseif ($line -like "RESULT: ACTION REQUIRED*" -or $line -like "FAIL:*") {
        Write-Host $line -ForegroundColor Red
    }
    elseif ($line -like "  TODO:*") { Write-Host $line -ForegroundColor Yellow }
    else { Write-Host $line }
}
