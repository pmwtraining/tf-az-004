Set-Location /home/student01/clouddrive/tf-az-004

$ErrorActionPreference = "Stop"
Set-Location /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/terraform

terraform version
if ($LASTEXITCODE -ne 0) { throw "Terraform version check failed." }
terraform init
if ($LASTEXITCODE -ne 0) { throw "Terraform init failed." }
terraform fmt -check
if ($LASTEXITCODE -ne 0) { throw "Terraform formatting check failed." }
terraform validate
if ($LASTEXITCODE -ne 0) { throw "Terraform validation failed." }
terraform plan
if ($LASTEXITCODE -ne 0) { throw "Terraform plan failed." }
Write-Host "Module 13 validation and plan completed. No apply or destroy was run by this script." -ForegroundColor Green
