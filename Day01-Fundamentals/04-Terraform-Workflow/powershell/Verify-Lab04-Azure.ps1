Set-Location (Join-Path $PSScriptRoot "..")
$ErrorActionPreference = "Stop"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host " Terraform Associate 004 - Lab04" -ForegroundColor Cyan
Write-Host " Azure Resource Verification" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$ResourceGroup = "rg-tf004-student01"
$StorageName = "sttf004student01sjtgd"
$ExpectedLocation = "norwayeast"

Write-Host "[1/3] Retrieving Storage Account from Azure..." -ForegroundColor Cyan

$Json = az storage account show `
    --name $StorageName `
    --resource-group $ResourceGroup `
    -o json

if ($LASTEXITCODE -ne 0) {
    throw "Unable to retrieve Storage Account from Azure."
}

$Storage = $Json | ConvertFrom-Json

Write-Host "`n[2/3] Checking Azure configuration..." -ForegroundColor Cyan

$Checks = @(
    @{ Name = "Storage Account name"; Actual = $Storage.name; Expected = $StorageName }
    @{ Name = "Resource group"; Actual = $Storage.resourceGroup; Expected = $ResourceGroup }
    @{ Name = "Location"; Actual = $Storage.location; Expected = $ExpectedLocation }
    @{ Name = "Provisioning state"; Actual = $Storage.provisioningState; Expected = "Succeeded" }
    @{ Name = "Account kind"; Actual = $Storage.kind; Expected = "StorageV2" }
    @{ Name = "Replication"; Actual = $Storage.sku.name; Expected = "Standard_LRS" }
    @{ Name = "Minimum TLS"; Actual = $Storage.minimumTlsVersion; Expected = "TLS1_2" }
)

foreach ($Check in $Checks) {
    if ($Check.Actual -ne $Check.Expected) {
        Write-Host "FAIL: $($Check.Name) - Expected $($Check.Expected), found $($Check.Actual)" -ForegroundColor Red
        throw "Azure verification failed."
    }

    Write-Host "PASS: $($Check.Name) = $($Check.Actual)" -ForegroundColor Green
}

Write-Host "`n[3/3] Checking Terraform state..." -ForegroundColor Cyan

terraform state list

if ($LASTEXITCODE -ne 0) {
    throw "Unable to inspect Terraform state."
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host " AZURE VERIFICATION PASSED" -ForegroundColor Green
Write-Host " Storage Account exists and matches configuration." -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green
