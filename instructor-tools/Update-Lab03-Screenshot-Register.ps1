$ErrorActionPreference = "Stop"

$registerPath = Join-Path $PSScriptRoot "SCREENSHOTS.md"
$imageDirectory = Join-Path $PSScriptRoot "images"
$backupPath = Join-Path $PSScriptRoot "SCREENSHOTS.md.pre-image-verification"

if (-not (Test-Path -LiteralPath $registerPath)) {
    throw "SCREENSHOTS.md was not found in $PSScriptRoot"
}
if (-not (Test-Path -LiteralPath $imageDirectory)) {
    throw "The images directory was not found: $imageDirectory"
}

if (-not (Test-Path -LiteralPath $backupPath)) {
    Copy-Item -LiteralPath $registerPath -Destination $backupPath
    Write-Host "Backup created: $backupPath"
}

$actualFiles = @{}
Get-ChildItem -LiteralPath $imageDirectory -File -Recurse |
    Where-Object { $_.Extension -match '^\.(png|jpg|jpeg)$' } |
    ForEach-Object { $actualFiles[$_.Name.ToLowerInvariant()] = $_.FullName }

$lines = [System.IO.File]::ReadAllLines($registerPath)
$completed = 0
$missing = [System.Collections.Generic.List[string]]::new()
$updatedLines = foreach ($line in $lines) {
    if ($line -match '^\| \d{2} \| `([^`]+)` \|.*\| \[[ xX]\] \|$') {
        $filename = $Matches[1]
        if ($actualFiles.ContainsKey($filename.ToLowerInvariant())) {
            $completed++
            $line -replace '\| \[[ xX]\] \|$', '| [x] |'
        }
        else {
            $missing.Add($filename)
            $line -replace '\| \[[ xX]\] \|$', '| [ ] |'
        }
    }
    else {
        $line
    }
}

[System.IO.File]::WriteAllLines(
    $registerPath,
    $updatedLines,
    [System.Text.UTF8Encoding]::new($false)
)

Write-Host ""
Write-Host "Screenshot register updated."
Write-Host "Images found: $($actualFiles.Count)"
Write-Host "Register entries matched: $($completed + $missing.Count)"
Write-Host "Entries marked complete: $completed"
Write-Host "Entries still outstanding: $($missing.Count)"

if ($missing.Count -gt 0) {
    Write-Host ""
    Write-Host "Files not found (their register boxes remain unchecked):"
    $missing | ForEach-Object { Write-Host " - $_" }
}

Write-Host ""
Write-Host "Completion summary remains unchanged and unchecked pending final review."
