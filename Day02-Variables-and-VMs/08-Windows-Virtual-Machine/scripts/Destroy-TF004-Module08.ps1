# INSTRUCTOR/STUDENT CLEANUP SCRIPT - PMWI Terraform Associate 004, Module 08
# Destructive action is gated by a reviewed plan and an explicit approval token.
# The assigned student resource group is NEVER deleted.

Set-Location "/usr/csuser/clouddrive/tf-az-004/Day02-Variables-and-VMs/08-Windows-Virtual-Machine/terraform"
Write-Host "Working directory: $((Get-Location).Path)" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"

function Stop-Cleanup {
    param([string]$Message)
    Write-Host "`nFAIL / STOP: $Message" -ForegroundColor Red
    exit 1
}

try {
    Write-Host "`n=== MODULE 08 CLEANUP PRE-FLIGHT ===" -ForegroundColor Cyan

    if (-not (Test-Path "./versions.tf") -or -not (Test-Path "./terraform.tfvars") -or -not (Test-Path "./.terraform.lock.hcl")) {
        Stop-Cleanup "Required Terraform configuration, tfvars, or lock file is missing."
    }

    $versionText = terraform version 2>&1
    $versionText | ForEach-Object { Write-Host $_ }
    if (($versionText -join "`n") -notmatch 'Terraform v1\.12\.2') {
        Stop-Cleanup "Terraform 1.12.2 is required."
    }

    $lockText = Get-Content "./.terraform.lock.hcl" -Raw
    if ($lockText -notmatch 'registry\.terraform\.io/hashicorp/azurerm' -or $lockText -notmatch 'version\s*=\s*"4\.74\.0"') {
        Stop-Cleanup "AzureRM provider lock is not pinned to 4.74.0."
    }

    $varsText = Get-Content "./terraform.tfvars" -Raw
    $rgMatch = [regex]::Match($varsText, '(?m)^\s*resource_group_name\s*=\s*"([^"]+)"')
    if (-not $rgMatch.Success) { Stop-Cleanup "Cannot read resource_group_name from terraform.tfvars." }
    $resourceGroup = $rgMatch.Groups[1].Value
    if ($resourceGroup -notmatch '^rg-tf004-student(0[1-9]|1[0-2])$') {
        Stop-Cleanup "Resource group '$resourceGroup' is not an approved TF-004 student resource group."
    }

    $accountJson = az account show -o json 2>&1
    if ($LASTEXITCODE -ne 0) { Stop-Cleanup "Azure CLI is not authenticated: $accountJson" }
    $account = $accountJson | ConvertFrom-Json
    if ($account.name -ne "Terraform" -or $account.state -ne "Enabled") {
        Stop-Cleanup "Active Azure subscription must be enabled and named Terraform."
    }

    Write-Host "PASS - Subscription: $($account.name)" -ForegroundColor Green
    Write-Host "PASS - Student resource group: $resourceGroup (will be preserved)" -ForegroundColor Green
    Write-Host "PASS - Terraform 1.12.2 / AzureRM 4.74.0" -ForegroundColor Green

    $workspace = (terraform workspace show 2>&1 | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $workspace -ne "default") {
        Stop-Cleanup "Expected Terraform workspace 'default'; found '$workspace'."
    }

    $stateLines = @(terraform state list 2>&1)
    if ($LASTEXITCODE -ne 0) { Stop-Cleanup "Unable to read Terraform state." }
    $managed = @($stateLines | Where-Object { $_ -match '^azurerm_' } | ForEach-Object { "$_".Trim() })
    $expected = @(
        "azurerm_network_interface.lab",
        "azurerm_network_interface_security_group_association.lab",
        "azurerm_network_security_group.lab",
        "azurerm_public_ip.lab",
        "azurerm_subnet.lab",
        "azurerm_virtual_network.lab",
        "azurerm_windows_virtual_machine.lab"
    )

    $unexpected = @($managed | Where-Object { $_ -notin $expected })
    $missing = @($expected | Where-Object { $_ -notin $managed })
    if ($unexpected.Count -gt 0) {
        Stop-Cleanup "Unexpected managed resources found in state: $($unexpected -join ', '). No action taken."
    }
    if ($missing.Count -gt 0) {
        Stop-Cleanup "Expected Module 08 resources missing from state: $($missing -join ', '). Inspect state manually. No action taken."
    }

    Write-Host "`nManaged resources scheduled for review:" -ForegroundColor Yellow
    $managed | ForEach-Object { Write-Host "  $_" }

    $rgCheck = az group exists --name $resourceGroup 2>&1
    if ($LASTEXITCODE -ne 0 -or "$rgCheck".Trim() -ne "true") {
        Stop-Cleanup "Student resource group does not exist or cannot be verified."
    }

    Write-Host "`n=== GENERATE DESTROY PLAN (NO CHANGES YET) ===" -ForegroundColor Cyan
    $planFile = "module08-cleanup.tfplan"
    if (Test-Path $planFile) {
        $suffix = Get-Date -Format "yyyyMMdd-HHmmss"
        $planFile = "module08-cleanup-$suffix.tfplan"
    }

    terraform plan -destroy -out="$planFile" -no-color
    if ($LASTEXITCODE -ne 0) { Stop-Cleanup "Destroy plan generation failed." }

    Write-Host "`n=== REVIEW THE EXACT DESTROY PLAN ===" -ForegroundColor Cyan
    terraform show -no-color $planFile
    if ($LASTEXITCODE -ne 0) { Stop-Cleanup "Could not display the destroy plan." }

    Write-Host "`nConfirm the plan contains only the seven Module 08 resources listed above." -ForegroundColor Yellow
    Write-Host "The student resource group '$resourceGroup' must NOT be destroyed." -ForegroundColor Yellow
    Write-Host "No resource will be destroyed unless you enter the exact approval token." -ForegroundColor Yellow

    $approval = Read-Host "To proceed, type DESTROY-MODULE08"
    if ($approval -cne "DESTROY-MODULE08") {
        Write-Host "Cleanup cancelled. No Azure resources were destroyed. Plan file retained: $planFile" -ForegroundColor Yellow
        exit 0
    }

    Write-Host "`n=== APPLY REVIEWED DESTROY PLAN ===" -ForegroundColor Red
    terraform apply $planFile
    if ($LASTEXITCODE -ne 0) { Stop-Cleanup "Terraform destroy plan apply failed. Inspect Azure and Terraform state before retrying." }

    Write-Host "`n=== VERIFY LAB RESOURCES REMOVED ===" -ForegroundColor Cyan
    $checks = @(
        @{Type="VM"; Name="vm-tf004-windows"; Args=@("vm","show","-g",$resourceGroup,"-n","vm-tf004-windows")},
        @{Type="NIC"; Name="nic-tf004-windows"; Args=@("network","nic","show","-g",$resourceGroup,"-n","nic-tf004-windows")},
        @{Type="Public IP"; Name="pip-tf004-windows"; Args=@("network","public-ip","show","-g",$resourceGroup,"-n","pip-tf004-windows")},
        @{Type="NSG"; Name="nsg-tf004-windows"; Args=@("network","nsg","show","-g",$resourceGroup,"-n","nsg-tf004-windows")},
        @{Type="VNet"; Name="vnet-tf004-windows"; Args=@("network","vnet","show","-g",$resourceGroup,"-n","vnet-tf004-windows")},
        @{Type="Subnet"; Name="snet-tf004-windows"; Args=@("network","vnet","subnet","show","-g",$resourceGroup,"--vnet-name","vnet-tf004-windows","-n","snet-tf004-windows")}
    )

    $verificationFailed = $false
    foreach ($item in $checks) {
        $azArgs = @($item.Args)
        $azOutput = & az @azArgs --query id -o tsv 2>&1
        $azExitCode = $LASTEXITCODE
        if ($azExitCode -eq 0) {
            Write-Host "FAIL - $($item.Type) still exists: $($item.Name)" -ForegroundColor Red
            $verificationFailed = $true
        } elseif (($azOutput | Out-String) -match 'ResourceNotFound|was not found|could not be found|was not found in') {
            Write-Host "PASS - $($item.Type) removed: $($item.Name)" -ForegroundColor Green
        } else {
            Write-Host "WARNING - Could not conclusively verify $($item.Type): $($item.Name) (Azure CLI exit $azExitCode; $($azOutput -join ' '))" -ForegroundColor Yellow
            $verificationFailed = $true
        }
    }

    $rgStillExists = az group exists --name $resourceGroup 2>&1
    if ($LASTEXITCODE -ne 0 -or "$rgStillExists".Trim() -ne "true") {
        Write-Host "FAIL - Student resource group could not be verified." -ForegroundColor Red
        $verificationFailed = $true
    } else {
        Write-Host "PASS - Student resource group preserved: $resourceGroup" -ForegroundColor Green
    }

    $remainingManaged = @(terraform state list 2>&1 | Where-Object { "$_" -match '^azurerm_' })
    if ($remainingManaged.Count -gt 0) {
        Write-Host "WARNING - Managed Azure resources remain in Terraform state:" -ForegroundColor Yellow
        $remainingManaged | ForEach-Object { Write-Host "  $_" }
        $verificationFailed = $true
    } else {
        Write-Host "PASS - No managed Azure resources remain in Module 08 state." -ForegroundColor Green
    }

    Remove-Item Env:TF_VAR_admin_password -ErrorAction SilentlyContinue

    if ($verificationFailed) {
        Stop-Cleanup "Post-destroy verification needs investigation. Do not delete state or plan files."
    }

    Write-Host "`nMODULE 08 CLEANUP COMPLETE." -ForegroundColor Green
    Write-Host "Student resource group preserved: $resourceGroup"
    Write-Host "Terraform state and destroy plan retained for instructor review."
    Write-Host "No resource group deletion was attempted."
}
catch {
    Write-Host "`nCLEANUP STOPPED: $($_.Exception.Message)" -ForegroundColor Red
    throw
}
