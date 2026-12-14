[CmdletBinding()]
param()

# INSTRUCTOR SCRIPT — read-only inventory before Module 08 cleanup.
# First executable command: move to and display the canonical repository path.
Set-Location "/usr/csuser/clouddrive/tf-az-004"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"
$ModulePath = Join-Path (Get-Location) "Day02-Variables-and-VMs/08-Windows-Virtual-Machine"
$TerraformPath = Join-Path $ModulePath "terraform"
$ExpectedResourceGroup = "rg-tf004-student01"

Write-Host "`n=== MODULE 08 READ-ONLY CLEANUP INVENTORY ===" -ForegroundColor Cyan

if (-not (Test-Path $TerraformPath -PathType Container)) {
    throw "Module 08 Terraform directory not found: $TerraformPath"
}
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    throw "Terraform CLI is not available."
}
if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    throw "Azure CLI is not available."
}

Write-Host "`n--- Terraform workspace and state ---" -ForegroundColor Yellow
$Workspace = & terraform "-chdir=$TerraformPath" workspace show
if ($LASTEXITCODE -ne 0) { throw "Unable to read Terraform workspace." }
Write-Host "Workspace: $Workspace"

$StatePath = Join-Path $TerraformPath "terraform.tfstate"
if (-not (Test-Path $StatePath -PathType Leaf)) {
    Write-Warning "No local terraform.tfstate found at the expected path. Do not initialize or destroy. We must locate the correct state first."
} else {
    Write-Host "Local state file exists: $StatePath" -ForegroundColor Green
    & terraform "-chdir=$TerraformPath" state list
    if ($LASTEXITCODE -ne 0) { throw "Unable to list resources in Module 08 state." }
}

Write-Host "`n--- Active Azure subscription ---" -ForegroundColor Yellow
$AccountJson = & az account show --output json
if ($LASTEXITCODE -ne 0) { throw "Azure CLI is not authenticated. No changes have been made." }
$Account = $AccountJson | ConvertFrom-Json
[pscustomobject]@{
    SubscriptionName = $Account.name
    SubscriptionId   = $Account.id
    TenantId         = $Account.tenantId
    State            = $Account.state
} | Format-List

if ($Account.name -ne "Terraform") {
    throw "The active subscription is not named 'Terraform'. Stop and verify the intended subscription before cleanup."
}

Write-Host "`n--- Azure resources in expected student resource group ---" -ForegroundColor Yellow
Write-Host "Resource group: $ExpectedResourceGroup"
$ResourcesJson = & az resource list --resource-group $ExpectedResourceGroup --query "[].{Name:name,Type:type,Location:location,Id:id}" --output json
if ($LASTEXITCODE -ne 0) { throw "Unable to list Azure resources in $ExpectedResourceGroup." }
$Resources = @($ResourcesJson | ConvertFrom-Json)
if ($Resources.Count -eq 0) {
    Write-Host "No Azure resources found in this resource group." -ForegroundColor Yellow
} else {
    $Resources | Select-Object Name, Type, Location | Format-Table -AutoSize
}

Write-Host "`n=== INVENTORY COMPLETE ===" -ForegroundColor Green
Write-Host "READ-ONLY: no terraform init, plan, apply, destroy, Azure create, update, or delete command was run."
Write-Host "Do not run destroy yet. Compare the Terraform state list with the Azure inventory first."
