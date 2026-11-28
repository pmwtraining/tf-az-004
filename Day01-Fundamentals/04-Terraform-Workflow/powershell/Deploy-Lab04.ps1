$OriginalLocation = Get-Location

Set-Location (Join-Path $PSScriptRoot "../terraform")
$ErrorActionPreference = "Stop"

try {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host " Terraform Associate 004 - Lab04" -ForegroundColor Cyan
    Write-Host " Storage Account Deployment" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan

    $ExpectedTerraform = "1.12.2"
    $ExpectedProvider = "4.74.0"
    $ExpectedLocation = "norwayeast"

    $TerraformDirectory = Join-Path $PSScriptRoot "../terraform"
    Set-Location $TerraformDirectory

    # Read student-specific configuration
    $TfVarsPath = Join-Path $TerraformDirectory "terraform.tfvars"

    if (-not (Test-Path $TfVarsPath)) {
        throw "terraform.tfvars is missing."
    }

    $TfVars = Get-Content $TfVarsPath -Raw

    function Get-TfVar {
        param([string]$Name)

        $Pattern = '(?m)^\s*' + [regex]::Escape($Name) + '\s*=\s*"([^"]+)"\s*$'
        $Match = [regex]::Match($TfVars, $Pattern)

        if (-not $Match.Success) {
            throw "Missing or invalid '$Name' in terraform.tfvars."
        }

        return $Match.Groups[1].Value
    }

    $SubscriptionId = Get-TfVar "subscription_id"
    $ResourceGroup = Get-TfVar "resource_group_name"
    $Location = Get-TfVar "location"
    $StorageName = Get-TfVar "storage_account_name"

    if ($SubscriptionId -notmatch '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$') {
        throw "Invalid subscription ID in terraform.tfvars."
    }

    if ($ResourceGroup -notmatch '^rg-tf004-student[0-9]{2}$') {
        throw "Resource group must use the assigned rg-tf004-studentNN naming pattern."
    }

    if ($Location -ne $ExpectedLocation) {
        throw "This lab must use $ExpectedLocation."
    }

    if ($StorageName -notmatch '^sttf004student[0-9]{2}[a-z0-9]{3,8}$') {
        throw "Storage Account name does not match the Lab04 naming standard."
    }

    # 1. Verify Terraform version
    Write-Host "[1/7] Checking Terraform version..."

    $VersionOutput = terraform version -json | ConvertFrom-Json

    if ($LASTEXITCODE -ne 0 -or $VersionOutput.terraform_version -ne $ExpectedTerraform) {
        throw "Expected Terraform $ExpectedTerraform."
    }

    Write-Host "PASS: Terraform $ExpectedTerraform" -ForegroundColor Green

    # 2. Verify provider lock file
    Write-Host "`n[2/7] Checking AzureRM provider lock file..."

    $LockFile = ".terraform.lock.hcl"

    if (-not (Test-Path $LockFile)) {
        throw ".terraform.lock.hcl is missing."
    }

    $LockContent = Get-Content $LockFile -Raw
    $ProviderPattern = '(?s)provider\s+"registry\.terraform\.io/hashicorp/azurerm"\s*\{.*?version\s*=\s*"' + [regex]::Escape($ExpectedProvider) + '"'

    if ($LockContent -notmatch $ProviderPattern) {
        throw "AzureRM provider must be locked to version $ExpectedProvider."
    }

    Write-Host "PASS: AzureRM provider $ExpectedProvider" -ForegroundColor Green

    # 3. Verify Azure subscription
    Write-Host "`n[3/7] Checking Azure subscription..."

    $AccountJson = az account show -o json

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to read the active Azure subscription. Run az login."
    }

    $Account = $AccountJson | ConvertFrom-Json

    if ($Account.id -ne $SubscriptionId) {
        throw "Selected Azure subscription does not match terraform.tfvars."
    }

    Write-Host "PASS: Subscription $($Account.name)" -ForegroundColor Green

    # 4. Verify assigned resource group
    Write-Host "`n[4/7] Checking assigned resource group..."

    $ResourceGroupJson = az group show --name $ResourceGroup -o json

    if ($LASTEXITCODE -ne 0) {
        throw "Cannot access assigned resource group $ResourceGroup."
    }

    $ResourceGroupInfo = $ResourceGroupJson | ConvertFrom-Json

    if ($ResourceGroupInfo.location -ne $ExpectedLocation) {
        throw "Assigned resource group is not in $ExpectedLocation."
    }

    Write-Host "PASS: $ResourceGroup ($ExpectedLocation)" -ForegroundColor Green

    # 5. Initialize and validate Terraform
    Write-Host "`n[5/7] Initializing and validating Terraform..."

    terraform init -lockfile=readonly

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform initialization failed."
    }

    terraform fmt -check

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform formatting check failed."
    }

    terraform validate

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform validation failed."
    }

    Write-Host "PASS: Terraform configuration validated" -ForegroundColor Green

    # 6. Generate and inspect saved plan
    Write-Host "`n[6/7] Generating Terraform plan..."

    terraform plan -out="lab04.tfplan"

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform plan failed. Deployment cancelled."
    }

    Write-Host "`nInspecting planned resource changes..." -ForegroundColor Cyan

    $PlanJson = terraform show -json "lab04.tfplan"

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to inspect saved Terraform plan."
    }

    $Plan = $PlanJson | ConvertFrom-Json
    $ManagedChanges = @($Plan.resource_changes | Where-Object { $_.mode -eq "managed" })

    if ($ManagedChanges.Count -ne 1) {
        throw "Safety check failed. Expected exactly one managed resource change; found $($ManagedChanges.Count)."
    }

    $Change = $ManagedChanges[0]
    $Actions = @($Change.change.actions)

    if ($Change.type -ne "azurerm_storage_account") {
        throw "Safety check failed. Unexpected resource type: $($Change.type)."
    }

    if ($Actions.Count -ne 1 -or $Actions[0] -ne "create") {
        throw "Safety check failed. The Storage Account must be created without replacement or deletion."
    }

    if ($Change.change.after.resource_group_name -ne $ResourceGroup) {
        throw "Safety check failed. Resource group does not match the assigned student resource group."
    }

    if ($Change.change.after.name -ne $StorageName) {
        throw "Safety check failed. Storage Account name does not match terraform.tfvars."
    }

    Write-Host "PASS: Exactly one Storage Account creation is planned." -ForegroundColor Green
    Write-Host "PASS: No other managed resources will be changed." -ForegroundColor Green
    Write-Host "PASS: Assigned resource group verified." -ForegroundColor Green

    # Display saved plan
    Write-Host "`nReviewing proposed changes..." -ForegroundColor Cyan

    terraform show "lab04.tfplan"

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to display Terraform plan."
    }

    # Explicit approval
    Write-Host "`n========================================" -ForegroundColor Yellow
    Write-Host " DEPLOYMENT APPROVAL REQUIRED" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow

    Write-Host "Student resource group: $ResourceGroup"
    Write-Host "Storage Account: $StorageName"
    Write-Host "Azure region: $Location"
    Write-Host "Expected action: Create one Storage Account."
    Write-Host "The existing student resource group will be retained."
    Write-Host "Terraform state will remain local."

    $Approval = Read-Host "`nType APPLY to approve deployment"

    if ($Approval -cne "APPLY") {
        Write-Host "`nDeployment cancelled. No resources created." -ForegroundColor Yellow
        return
    }

    # 7. Apply exact saved plan
    Write-Host "`n[7/7] Applying approved Terraform plan..." -ForegroundColor Cyan

    terraform apply "lab04.tfplan"

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform apply failed. Check Azure deployment status."
    }

    Write-Host "`nDeployment completed successfully." -ForegroundColor Green

    Write-Host "`nTerraform outputs:" -ForegroundColor Cyan

    terraform output

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to retrieve Terraform outputs."
    }

    Write-Host "`nLab04 deployment stage complete." -ForegroundColor Green
}
finally {
    Set-Location $OriginalLocation
}
