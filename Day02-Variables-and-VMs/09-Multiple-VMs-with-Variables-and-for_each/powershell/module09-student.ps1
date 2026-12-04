# STUDENT — Module 09: Multiple VMs with Variables and for_each
# Run from Azure Cloud Shell PowerShell. This prepares and validates only.
# It does not apply or destroy infrastructure.

Set-Location "/usr/csuser/clouddrive/tf-az-004/Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each/terraform"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan
$ErrorActionPreference = "Stop"

Write-Host "`n== Terraform version =="
terraform version
if ((terraform version | Select-Object -First 1) -ne "Terraform v1.12.2") {
    throw "Terraform 1.12.2 is required. Stop and contact the instructor."
}

Write-Host "`n== Create student variables file =="
if (-not (Test-Path "terraform.tfvars")) {
    Copy-Item "terraform.tfvars.example" "terraform.tfvars"
    Write-Host "Created terraform.tfvars. Edit it with your subscription ID, SSH public key and workstation CIDR."
} else {
    Write-Host "terraform.tfvars already exists; leaving it unchanged."
}

Write-Host "`n== Initialize providers =="
terraform init
if ($LASTEXITCODE -ne 0) { throw "terraform init failed." }

Write-Host "`n== Check provider lock file =="
if (-not (Test-Path ".terraform.lock.hcl")) { throw "Provider lock file was not generated." }
$Lock = Get-Content ".terraform.lock.hcl" -Raw
if ($Lock -notmatch 'version\s*=\s*"4\.74\.0"') { throw "AzureRM 4.74.0 not found in lock file." }

Write-Host "`n== Format check =="
terraform fmt -check -recursive
if ($LASTEXITCODE -ne 0) { throw "terraform fmt check failed." }

Write-Host "`n== Validate =="
terraform validate
if ($LASTEXITCODE -ne 0) { throw "terraform validate failed." }

Write-Host "`n== Provider versions =="
terraform providers

Write-Host "`n== Plan =="
terraform plan
if ($LASTEXITCODE -ne 0) { throw "terraform plan failed." }

Write-Host "`nNo apply or destroy has been run. Review the plan with your instructor."
Write-Host "Deployment requires explicit instructor authorization."
