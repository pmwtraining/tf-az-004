Set-Location (Join-Path $PSScriptRoot "../terraform")
$ErrorActionPreference = "Stop"

$TerraformDirectory = Join-Path $PSScriptRoot "../terraform"
Set-Location $TerraformDirectory

$MainFile = "./main.tf"

Write-Host "`nLab04 - Storage Replication Change" -ForegroundColor Cyan

$Content = Get-Content $MainFile -Raw

if ($Content -notmatch 'account_replication_type\s*=\s*"LRS"') {
    throw "Expected LRS configuration was not found. No changes made."
}

$Content = $Content -replace 'account_replication_type\s*=\s*"LRS"', 'account_replication_type = "GRS"'
Set-Content -Path $MainFile -Value $Content

Write-Host "Configuration changed from LRS to GRS." -ForegroundColor Green

terraform fmt

if ($LASTEXITCODE -ne 0) {
    throw "Terraform formatting failed."
}

Write-Host "`nGenerating Terraform plan..." -ForegroundColor Cyan

terraform plan -out="lab04-grs.tfplan"

if ($LASTEXITCODE -ne 0) {
    throw "Terraform plan failed."
}

Write-Host "`nReviewing proposed changes..." -ForegroundColor Cyan

terraform show "lab04-grs.tfplan"

if ($LASTEXITCODE -ne 0) {
    throw "Unable to display plan."
}

$Approval = Read-Host "`nType APPLY to approve the LRS-to-GRS change"

if ($Approval -cne "APPLY") {
    Write-Host "Change not applied. Configuration remains set to GRS." -ForegroundColor Yellow
    Write-Host "Restore LRS in main.tf before continuing." -ForegroundColor Yellow
    exit 0
}

terraform apply "lab04-grs.tfplan"

if ($LASTEXITCODE -ne 0) {
    throw "Terraform apply failed."
}

Write-Host "`nReplication update completed." -ForegroundColor Green
terraform output
