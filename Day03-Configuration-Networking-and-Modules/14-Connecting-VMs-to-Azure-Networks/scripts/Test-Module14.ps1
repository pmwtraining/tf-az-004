Set-Location -LiteralPath "/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks/terraform"
$ErrorActionPreference = "Stop"
terraform version
if ($LASTEXITCODE -ne 0) { throw "Terraform CLI check failed." }
terraform init -input=false
if ($LASTEXITCODE -ne 0) { throw "terraform init failed." }
terraform fmt -check
if ($LASTEXITCODE -ne 0) { throw "terraform fmt -check failed; run terraform fmt and repeat." }
terraform validate -no-color
if ($LASTEXITCODE -ne 0) { throw "terraform validate failed." }
terraform plan -input=false -no-color
if ($LASTEXITCODE -ne 0) { throw "terraform plan failed." }
