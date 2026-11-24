$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$labDirectory = Join-Path $repoRoot "Day01-Fundamentals/03-Variables-and-Outputs"

$registerPath = Join-Path $labDirectory "SCREENSHOTS.md"
$imageDirectory = Join-Path $labDirectory "images"
$backupPath = Join-Path $labDirectory "SCREENSHOTS.md.pre-image-verification"

if (-not (Test-Path -LiteralPath $registerPath)) {
    throw "SCREENSHOTS.md was not found: $registerPath"
}

if (-not (Test-Path -LiteralPath $imageDirectory)) {
    throw "Images directory was not found: $imageDirectory"
}

if (-not (Test-Path -LiteralPath $backupPath)) {
    Copy-Item -LiteralPath $registerPath -Destination $backupPath
}

$actualFiles = @{}
Get-ChildItem -LiteralPath $imageDirectory -File -Recurse |
    Where-Object { $_.Extension -match '^\.(png|jpg|jpeg)$' } |
    ForEach-Object {
        $actualFiles[$_.Name.ToLowerInvariant()] = $_.FullName
    }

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
    [string[]]$updatedLines,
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
    Write-Host "Files not found:"
    $missing | ForEach-Object { Write-Host " - $_" }
}
