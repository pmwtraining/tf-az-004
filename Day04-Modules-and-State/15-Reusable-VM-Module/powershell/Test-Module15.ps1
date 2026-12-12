Set-Location "/home/student01"
$ErrorActionPreference = "Stop"
$TFDir = "/home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/15-Reusable-VM-Module/terraform"
Set-Location $TFDir
terraform version
if ($LASTEXITCODE -ne 0) { throw "Terraform version check failed." }
terraform fmt -check -recursive
if ($LASTEXITCODE -ne 0) { throw "Formatting check failed." }
terraform init -input=false
if ($LASTEXITCODE -ne 0) { throw "Terraform init failed." }
terraform validate -no-color
if ($LASTEXITCODE -ne 0) { throw "Terraform validation failed." }
terraform plan -input=false -no-color
if ($LASTEXITCODE -ne 0) { throw "Terraform plan failed." }