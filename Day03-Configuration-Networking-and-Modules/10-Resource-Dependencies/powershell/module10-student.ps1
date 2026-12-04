# STUDENT SCRIPT — Module 10
# FIRST EXECUTABLE COMMAND: enter the canonical course repository.
Set-Location "/usr/csuser/clouddrive/tf-az-004"

$ErrorActionPreference = "Stop"
$TFPath = "/usr/csuser/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/terraform"
Write-Host "Working directory: $((Get-Location).Path)" -ForegroundColor Green
if (-not (Test-Path $TFPath)) { throw "Module 10 Terraform directory not found: $TFPath" }
Set-Location $TFPath
Write-Host "Terraform directory: $((Get-Location).Path)" -ForegroundColor Green
terraform version
terraform init
terraform fmt -check
terraform validate
terraform graph | Set-Content "/tmp/tf004-module10-dependencies.dot"
Write-Host "Graph saved to /tmp/tf004-module10-dependencies.dot" -ForegroundColor Green
Write-Host "Review the graph, then run terraform plan."
Write-Host "This script does not apply or destroy infrastructure."
