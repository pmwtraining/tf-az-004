Set-Location /home/student01/clouddrive/tf-az-004

$ErrorActionPreference = "Stop"
Set-Location /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/terraform

Write-Warning "Module 14 must be fully cleaned up before destroying Module 13."
$Confirmation = Read-Host "Type DESTROY-MODULE-13 to continue"
if ($Confirmation -ne "DESTROY-MODULE-13") {
    Write-Host "Cleanup cancelled."
    exit 0
}
terraform destroy
if ($LASTEXITCODE -ne 0) { throw "Terraform destroy failed." }
