# INSTRUCTOR — Module 09 local validation
# This script performs local/static checks only. It does not contact Azure.

Set-Location "/usr/csuser/clouddrive/tf-az-004"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan
$ErrorActionPreference = "Stop"
$Lab = "Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each"
$Failures = 0

function Check([string]$Name, [bool]$Ok, [string]$Detail = "") {
    if ($Ok) { Write-Host "[PASS] $Name $Detail" -ForegroundColor Green }
    else { Write-Host "[FAIL] $Name $Detail" -ForegroundColor Red; $script:Failures++ }
}

$Required = @(
    "$Lab/README.md",
    "$Lab/SCREENSHOTS.md",
    "$Lab/terraform/versions.tf",
    "$Lab/terraform/provider.tf",
    "$Lab/terraform/variables.tf",
    "$Lab/terraform/main.tf",
    "$Lab/terraform/outputs.tf",
    "$Lab/terraform/terraform.tfvars.example",
    "$Lab/bash/module09-student.sh",
    "$Lab/powershell/module09-student.ps1"
)
foreach ($File in $Required) { Check "File exists: $File" (Test-Path $File) }

$Versions = Get-Content "$Lab/terraform/versions.tf" -Raw
$Provider = Get-Content "$Lab/terraform/provider.tf" -Raw
$Variables = Get-Content "$Lab/terraform/variables.tf" -Raw
$Main = Get-Content "$Lab/terraform/main.tf" -Raw
$Outputs = Get-Content "$Lab/terraform/outputs.tf" -Raw
$Readme = Get-Content "$Lab/README.md" -Raw
$Bash = Get-Content "$Lab/bash/module09-student.sh" -Raw
$PS = Get-Content "$Lab/powershell/module09-student.ps1" -Raw

Check "Terraform CLI pinned exactly to 1.12.2" ($Versions -match 'required_version\s*=\s*"= 1\.12\.2"')
Check "AzureRM pinned exactly to 4.74.0" ($Versions -match 'version\s*=\s*"= 4\.74\.0"')
Check "AzureRM provider uses registration none" ($Provider -match 'resource_provider_registrations\s*=\s*"none"')
Check "Complex VM map(object(...)) defined" ($Variables -match 'map\(object\(')
Check "Three required VM keys validated" ($Variables -match 'contains\(keys\(var\.vms\), "web"\)' -and $Variables -match 'contains\(keys\(var\.vms\), "app"\)' -and $Variables -match 'contains\(keys\(var\.vms\), "database"\)')
Check "for_each used for VM instances" ($Main -match 'resource "azurerm_linux_virtual_machine" "vm"\s*\{\s*for_each\s*=\s*var\.vms')
Check "for_each used for IP and NIC" ($Main -match 'resource "azurerm_public_ip" "vm"\s*\{\s*for_each\s*=\s*var\.vms' -and $Main -match 'resource "azurerm_network_interface" "vm"\s*\{\s*for_each\s*=\s*var\.vms')
Check "Existing student RG data source used" ($Main -match 'data "azurerm_resource_group" "student"')
Check "No resource group creation" (-not ($Main -match 'resource "azurerm_resource_group"'))
Check "SSH ingress restricted to variable CIDR" ($Main -match 'source_address_prefix\s*=\s*var\.ssh_source_address_prefix')
Check "No unrestricted SSH rule" (-not ($Main -match 'source_address_prefix\s*=\s*"\*"'))
Check "Password authentication disabled" ($Main -match 'disable_password_authentication\s*=\s*true')
Check "Outputs use map comprehensions" ($Outputs -match 'for key,')
Check "README includes objective mapping and cleanup" ($Readme -match 'Certification alignment' -and $Readme -match 'Cleanup — mandatory')
Check "Bash script does not apply/destroy" (-not ($Bash -match 'terraform\s+(apply|destroy)'))
Check "PowerShell script does not apply/destroy" (-not ($PS -match 'terraform\s+(apply|destroy)'))
Check "Student shell scripts pin CLI 1.12.2" ($Bash -match 'Terraform v1\.12\.2' -and $PS -match 'Terraform v1\.12\.2')

Write-Host "`n=== SUMMARY ===" -ForegroundColor Cyan
if ($Failures -eq 0) {
    Write-Host "PASS — all local/static checks passed. This does not replace terraform init, fmt, validate, plan, or live instructor testing." -ForegroundColor Green
} else {
    Write-Host "FAIL — $Failures check(s) failed." -ForegroundColor Red
    exit 1
}
