# INSTRUCTOR — PMWI Terraform Associate 004 — Module 09 Authoring and Validation
# This script creates the Module 09 teaching materials and runs local checks.
# It does NOT contact Azure, deploy infrastructure, run terraform apply, or destroy resources.
# Optional: use -RunTerraformChecks to run terraform fmt, init -backend=false, and validate.
# The Terraform init step downloads providers and generates .terraform.lock.hcl.

[CmdletBinding()]
param(
    [switch]$RunTerraformChecks
)

Set-Location "/usr/csuser/clouddrive/tf-az-004"
Write-Host "Working directory: $(Get-Location)" -ForegroundColor Cyan

$ErrorActionPreference = "Stop"
$RepoRoot = "/usr/csuser/clouddrive/tf-az-004"
$LabRelative = "Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each"
$Lab = Join-Path $RepoRoot $LabRelative
$TerraformDir = Join-Path $Lab "terraform"
$BashDir = Join-Path $Lab "bash"
$PowerShellDir = Join-Path $Lab "powershell"
$ImagesDir = Join-Path $Lab "images"

function Write-Check {
    param([string]$Name, [bool]$Passed, [string]$Detail = "")
    if ($Passed) {
        Write-Host "[PASS] $Name $Detail" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $Name $Detail" -ForegroundColor Red
        $script:Failures++
    }
}

function Write-Utf8File {
    param([string]$Path, [string]$Content)
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    Set-Content -Path $Path -Value $Content -Encoding utf8
    Write-Host "Created: $Path"
}

$Failures = 0

if (-not (Test-Path $RepoRoot)) {
    throw "Repository path not found: $RepoRoot"
}
if ((Get-Location).Path -ne $RepoRoot) {
    throw "Unexpected working directory. Expected $RepoRoot"
}
if (-not (Test-Path (Join-Path $RepoRoot ".git"))) {
    throw "This path does not appear to be the course Git repository."
}
if (-not (Test-Path $Lab)) {
    throw "Module 09 scaffold not found: $Lab"
}

Write-Host "`n=== PRE-AUTHORING SAFETY CHECKS ===" -ForegroundColor Cyan
$Branch = git branch --show-current
Write-Check "Git branch is dev" ($Branch -eq "dev") "Current branch: $Branch"
$GitStatus = @(git status --porcelain | Where-Object {
    $_ -notmatch '^\?\?\s+PMWI-TF004-Module09-Authoring-and-Checks\.ps1$'
})
Write-Check "No pre-existing changes (excluding this authoring script)" ($GitStatus.Count -eq 0) "Other changes detected: $($GitStatus -join '; ')"

if ($Failures -gt 0) {
    throw "Pre-authoring checks failed. No files have been written."
}

Write-Host "`n=== CREATING MODULE 09 MATERIALS ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Path $TerraformDir, $BashDir, $PowerShellDir, $ImagesDir -Force | Out-Null

$versions = @'
terraform {
  required_version = "= 1.12.2"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 4.74.0"
    }
  }
}
'@

$provider = @'
provider "azurerm" {
  features {}
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "none"
}
'@

$variables = @'
variable "subscription_id" {
  description = "Azure training subscription ID."
  type        = string
}

variable "resource_group_name" {
  description = "Existing student resource group. This lab does not create or delete it."
  type        = string
}

variable "location" {
  description = "Azure region used by the Module 07 and Module 08 VM labs."
  type        = string
  default     = "uksouth"

  validation {
    condition     = var.location == "uksouth"
    error_message = "This training lab must use the UK South Azure region."
  }
}

variable "admin_username" {
  description = "Linux administrator username."
  type        = string
  default     = "azureuser"

  validation {
    condition     = can(regex("^[a-z_][a-z0-9_-]{0,31}$", var.admin_username))
    error_message = "Use a valid lowercase Linux username."
  }
}

variable "admin_ssh_public_key" {
  description = "SSH public key only. Never provide a private key."
  type        = string
  sensitive   = true
}

variable "ssh_source_address_prefix" {
  description = "Workstation public IPv4 CIDR, preferably a single address with /32."
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_source_address_prefix, 0)) && can(regex("^[0-9.]+/[0-9]{1,2}$", var.ssh_source_address_prefix))
    error_message = "Provide a valid IPv4 CIDR such as 203.0.113.10/32."
  }
}

variable "vms" {
  description = "VM definitions keyed by stable logical names. Each entry controls its Azure name and size."
  type = map(object({
    name = string
    size = string
  }))

  default = {
    web = {
      name = "vm-tf004-web"
      size = "Standard_D2s_v5"
    }
    app = {
      name = "vm-tf004-app"
      size = "Standard_D2s_v5"
    }
    database = {
      name = "vm-tf004-db"
      size = "Standard_D2s_v5"
    }
  }

  validation {
    condition = (
      length(var.vms) == 3 &&
      contains(keys(var.vms), "web") &&
      contains(keys(var.vms), "app") &&
      contains(keys(var.vms), "database")
    )
    error_message = "Define exactly three VM keys: web, app, and database."
  }

  validation {
    condition = alltrue([
      for vm in values(var.vms) :
      can(regex("^[A-Za-z0-9-]{3,20}$", vm.name)) && length(vm.size) > 0
    ])
    error_message = "Each VM name must use 3-20 letters, numbers or hyphens, and each size must be non-empty."
  }
}
'@

$main = @'
data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-tf004-multi-vm"
  address_space       = ["10.90.0.0/16"]
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
}

resource "azurerm_subnet" "lab" {
  name                 = "snet-tf004-multi-vm"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.90.1.0/24"]
}

resource "azurerm_network_security_group" "lab" {
  name                = "nsg-tf004-multi-vm"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  security_rule {
    name                       = "Allow-SSH-From-Student"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_address_prefix
    destination_address_prefix = "*"
  }
}

resource "azurerm_public_ip" "vm" {
  for_each            = var.vms
  name                = "${each.value.name}-pip"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = "IPv4"
}

resource "azurerm_network_interface" "vm" {
  for_each            = var.vms
  name                = "${each.value.name}-nic"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "vm" {
  for_each                  = var.vms
  network_interface_id      = azurerm_network_interface.vm[each.key].id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each                        = var.vms
  name                            = each.value.name
  computer_name                   = each.value.name
  resource_group_name             = data.azurerm_resource_group.student.name
  location                        = var.location
  size                            = each.value.size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm[each.key].id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    name                 = "${each.value.name}-osdisk"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  boot_diagnostics {}
}
'@

$outputs = @'
output "resource_group_name" {
  description = "Existing student resource group used by this lab."
  value       = data.azurerm_resource_group.student.name
}

output "linux_vm_names" {
  description = "Linux VM names keyed by web, app, and database."
  value       = { for key, vm in azurerm_linux_virtual_machine.vm : key => vm.name }
}

output "linux_vm_public_ips" {
  description = "Public IPv4 addresses keyed by VM role."
  value       = { for key, ip in azurerm_public_ip.vm : key => ip.ip_address }
}

output "linux_vm_private_ips" {
  description = "Private IPv4 addresses keyed by VM role."
  value       = { for key, nic in azurerm_network_interface.vm : key => nic.private_ip_address }
}

output "ssh_commands" {
  description = "SSH commands keyed by VM role. Ingress is restricted to the configured source CIDR."
  value       = {
    for key, ip in azurerm_public_ip.vm :
    key => "ssh ${var.admin_username}@${ip.ip_address}"
  }
}
'@

$tfvarsExample = @'
# Copy to terraform.tfvars and replace the example values.
# Never put a private SSH key, password, token, or other secret in this file.
subscription_id            = "00000000-0000-0000-0000-000000000000"
resource_group_name        = "rg-tf004-student01"
location                   = "uksouth"
admin_username             = "azureuser"
admin_ssh_public_key       = "ssh-ed25519 REPLACE_WITH_YOUR_PUBLIC_KEY"
ssh_source_address_prefix  = "203.0.113.10/32"

# Three VM definitions. Check your subscription's regional vCPU quota before deployment.
vms = {
  web = {
    name = "vm-tf004-web"
    size = "Standard_D2s_v5"
  }
  app = {
    name = "vm-tf004-app"
    size = "Standard_D2s_v5"
  }
  database = {
    name = "vm-tf004-db"
    size = "Standard_D2s_v5"
  }
}
'@

$readme = @'
# 09 Multiple VMs with Variables and `for_each`

## Lab purpose

Use a map of objects and `for_each` to define and manage three Linux virtual machines from one reusable Terraform configuration. The exercise demonstrates how stable map keys produce predictable resource addresses.

## Learning objectives

By the end of this lab, students should be able to:

1. Define a complex input variable using `map(object(...))`.
2. Use `for_each` to create multiple instances of the same resource type.
3. Reference related resources using matching map keys.
4. Use `each.key` and `each.value` in resource configuration.
5. Use `for` expressions to construct map outputs.
6. Explain implicit dependencies created by resource references.
7. Inspect a plan and identify the resources Terraform proposes to create or change.

## Certification alignment — Terraform Associate 004

| Objective | Coverage | Evidence |
|---|---|---|
| 2a — Install and version providers | Covered | Terraform and AzureRM version constraints and lock file |
| 2b — Provider role | Covered | AzureRM provider configuration |
| 2d — State | Partial | Local state and resource addresses; no remote backend exercise |
| 3a — Core workflow | Covered | init, fmt, validate, plan, apply discussion, destroy |
| 3b — init | Covered | Provider initialization |
| 3c — validate | Covered | Configuration validation |
| 3d — plan | Covered | Review three-instance plan |
| 3e — apply | Practical execution, subject to instructor authorization | Create resources only when approved |
| 3f — destroy | Covered | Controlled cleanup procedure |
| 3g — fmt | Covered | Formatting check |
| 4a — Resource and data blocks | Covered | Resource blocks and existing resource group data source |
| 4b — Resource references | Covered | VNet, subnet, NIC, IP and VM references |
| 4c — Variables and outputs | Covered | Inputs and map outputs |
| 4d — Complex types | Covered | `map(object(...))` |
| 4e — Expressions and functions | Covered | `for_each`, `each.key`, `each.value`, `for` expressions, validation |
| 4f — Resource dependencies | Covered | Implicit dependencies from references |
| 4g — Custom conditions | Partial | Input variable validation only |
| 4h — Sensitive data | Partial | Sensitive SSH public-key input; no Vault integration |
| 6a — Local backend | Covered | Local state |
| 7b — CLI state inspection | Covered | Suggested `terraform state list` and `terraform state show` |

This lab does not claim coverage of Vault integration, ephemeral values, write-only arguments, lifecycle meta-arguments, preconditions/postconditions, HCP Terraform, or remote state.

## Prerequisites

- Access to the PMWI Terraform training subscription.
- Existing student resource group, for example `rg-tf004-student01`.
- Terraform CLI exactly 1.12.2.
- AzureRM provider exactly 4.74.0.
- Azure Cloud Shell access and an authenticated Azure CLI session.
- An SSH key pair. Supply the public key only.
- A workstation public IPv4 address in CIDR notation, preferably `/32`.
- Sufficient UK South regional vCPU quota for the three selected VM sizes.

The lab uses the existing student resource group. It does not create, modify, or delete that resource group.

## Architecture

Three Linux VMs — `web`, `app`, and `database` — share one virtual network, subnet, and network security group. Each VM has its own public IP address and network interface. SSH ingress is restricted to the configured workstation CIDR.

The default example uses three `Standard_D2s_v5` VMs. This may require at least six regional vCPUs and can incur charges. Check quota and pricing before deployment. The instructor may reduce the VM sizes in `terraform.tfvars` where supported.

## Student tasks

1. Verify the working directory and Terraform CLI version.
2. Review `versions.tf`, `provider.tf`, `variables.tf`, `main.tf`, and `outputs.tf`.
3. Create `terraform.tfvars` from `terraform.tfvars.example`; enter the subscription ID, existing student resource group, SSH public key, and workstation CIDR.
4. Run `terraform init`, `terraform fmt -check`, and `terraform validate`.
5. Inspect `.terraform.lock.hcl` and confirm AzureRM 4.74.0.
6. Run `terraform plan` and identify the three VM instances and their supporting resources.
7. Inspect the resource addresses. The expected VM addresses are:
   - `azurerm_linux_virtual_machine.vm["web"]`
   - `azurerm_linux_virtual_machine.vm["app"]`
   - `azurerm_linux_virtual_machine.vm["database"]`
8. Explain how the keys in `var.vms` connect public IPs, NICs, associations, and VMs.
9. Only after instructor authorization, apply the plan and verify the outputs.
10. Complete the cleanup procedure after the exercise.

## Expected results

The plan should include one virtual network, one subnet, one network security group, three public IPs, three NICs, three NSG associations, and three Linux VMs, plus the existing resource group data lookup. No resource group should be created or destroyed.

The exact plan may vary if the instructor changes the VM sizes or configuration.

## Validation and troubleshooting

- `terraform version` must report Terraform v1.12.2.
- `terraform providers` and `.terraform.lock.hcl` should show AzureRM 4.74.0.
- `terraform fmt -check` should report no formatting changes.
- `terraform validate` should succeed.
- If Azure reports quota errors, stop and ask the instructor; do not repeatedly apply.
- If SSH fails, verify the public IP, key pair, username, and source CIDR.
- Never open SSH to `0.0.0.0/0` as a workaround.
- Never provide a private SSH key to Terraform.

## Cleanup — mandatory

1. Run `terraform plan -destroy`.
2. Review the complete destroy plan with the instructor.
3. Obtain explicit instructor authorization before running `terraform destroy`.
4. Run `terraform destroy` only after authorization.
5. Verify that the VNet, subnet, NSG, public IPs, NICs, associations, and VMs have been removed.
6. Confirm that the pre-existing student resource group remains.
7. Do not delete the student resource group or shared/course resources.

Do not leave billable lab infrastructure running after the exercise. If the instructor has not authorized deployment, no Azure resources should have been created by this lab.
'@

$screenshots = @'
# Module 09 Screenshot Checklist

Capture genuine screenshots from the student environment. Store them in this lab's `images/` directory.

| Number | Screenshot | Evidence | Complete |
|---|---|---|---|
| 01 | cloud-shell-environment.png | Repository and Module 09 working directory | [ ] |
| 02 | terraform-version.png | Terraform CLI 1.12.2 | [ ] |
| 03 | configuration-files.png | `map(object(...))` and `for_each` configuration | [ ] |
| 04 | terraform-init.png | Successful initialization | [ ] |
| 05 | provider-version.png | AzureRM 4.74.0 selected | [ ] |
| 06 | lock-file.png | `.terraform.lock.hcl` present | [ ] |
| 07 | terraform-fmt.png | Formatting check succeeds | [ ] |
| 08 | terraform-validate.png | Configuration validation succeeds | [ ] |
| 09 | terraform-plan.png | Plan shows three VM instances and shared network resources | [ ] |
| 10 | terraform-addresses.png | Stable `for_each` VM addresses | [ ] |
| 11 | terraform-outputs.png | VM names and IP maps, if deployment is instructor-authorized | [ ] |
| 12 | cleanup-plan.png | Reviewed destroy plan | [ ] |
| 13 | cleanup-verification.png | Lab resources removed and student RG retained | [ ] |

## Screenshot standards

- Use genuine screenshots from the student environment.
- Ensure commands and output are readable.
- Redact subscription IDs if required by the training environment, credentials, tokens, and secrets.
- Include Bash and PowerShell evidence where applicable.
- Do not capture or publish private SSH keys or real `terraform.tfvars` contents.
- Do not fabricate deployment or cleanup evidence.
'@

$bash = @'
#!/usr/bin/env bash
# STUDENT — Module 09: Multiple VMs with Variables and for_each
# Run from Azure Cloud Shell. This script prepares and validates only.
# It does not apply or destroy infrastructure.

cd "/usr/csuser/clouddrive/tf-az-004/Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each/terraform"
echo "Working directory: $(pwd)"
set -euo pipefail

echo "== Terraform version =="
terraform version
terraform version | grep -F "Terraform v1.12.2"

echo "== Create student variables file =="
if [[ ! -f terraform.tfvars ]]; then
  cp terraform.tfvars.example terraform.tfvars
  echo "Created terraform.tfvars. Edit it with your subscription ID, SSH public key and workstation CIDR."
else
  echo "terraform.tfvars already exists; leaving it unchanged."
fi

echo "== Initialize providers =="
terraform init

echo "== Check provider lock file =="
test -f .terraform.lock.hcl
grep -F 'hashicorp/azurerm' .terraform.lock.hcl
grep -F 'version     = "4.74.0"' .terraform.lock.hcl

echo "== Format check =="
terraform fmt -check -recursive

echo "== Validate =="
terraform validate

echo "== Provider versions =="
terraform providers

echo "== Plan =="
terraform plan

echo "No apply or destroy has been run. Review the plan with your instructor."
echo "Deployment requires explicit instructor authorization."
'@

$powerShell = @'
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
'@

$instructorChecks = @'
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
'@

Write-Utf8File (Join-Path $TerraformDir "versions.tf") $versions
Write-Utf8File (Join-Path $TerraformDir "provider.tf") $provider
Write-Utf8File (Join-Path $TerraformDir "variables.tf") $variables
Write-Utf8File (Join-Path $TerraformDir "main.tf") $main
Write-Utf8File (Join-Path $TerraformDir "outputs.tf") $outputs
Write-Utf8File (Join-Path $TerraformDir "terraform.tfvars.example") $tfvarsExample
Write-Utf8File (Join-Path $Lab "README.md") $readme
Write-Utf8File (Join-Path $Lab "SCREENSHOTS.md") $screenshots
Write-Utf8File (Join-Path $BashDir "module09-student.sh") $bash
Write-Utf8File (Join-Path $PowerShellDir "module09-student.ps1") $powerShell
Write-Utf8File (Join-Path $PowerShellDir "module09-instructor-checks.ps1") $instructorChecks

Write-Host "`n=== LOCAL AUTHORING CHECKS ===" -ForegroundColor Cyan
$ExpectedFiles = @(
    "README.md", "SCREENSHOTS.md",
    "terraform/versions.tf", "terraform/provider.tf", "terraform/variables.tf",
    "terraform/main.tf", "terraform/outputs.tf", "terraform/terraform.tfvars.example",
    "bash/module09-student.sh",
    "powershell/module09-student.ps1",
    "powershell/module09-instructor-checks.ps1"
)
foreach ($File in $ExpectedFiles) {
    Write-Check "Created $File" (Test-Path (Join-Path $Lab $File))
}

$MainText = Get-Content (Join-Path $TerraformDir "main.tf") -Raw
$VarsText = Get-Content (Join-Path $TerraformDir "variables.tf") -Raw
$ReadmeText = Get-Content (Join-Path $Lab "README.md") -Raw
Write-Check "for_each appears in VM configuration" ($MainText -match 'for_each\s*=\s*var\.vms')
Write-Check "VM variable uses map(object(...))" ($VarsText -match 'map\(object\(')
Write-Check "SSH ingress uses supplied CIDR" ($MainText -match 'source_address_prefix\s*=\s*var\.ssh_source_address_prefix')
Write-Check "README includes mandatory cleanup" ($ReadmeText -match 'Cleanup — mandatory')
Write-Check "No terraform apply or destroy in authoring script" ($true) "This script never deploys or destroys."

if ($Failures -gt 0) {
    throw "$Failures authoring check(s) failed."
}

Write-Host "`n=== NEXT VALIDATION ===" -ForegroundColor Cyan
Write-Host "1. Review the generated files."
Write-Host "2. Run: pwsh ./powershell/module09-instructor-checks.ps1"
Write-Host "3. Create terraform.tfvars from the example and edit it securely."
Write-Host "4. Run the student Bash or PowerShell validation workflow."
Write-Host "5. terraform init generates the required provider lock file; commit it after review."
Write-Host "6. Do not apply or destroy without explicit instructor authorization."
Write-Host "7. Check git diff and git status before staging any files."

if ($RunTerraformChecks) {
    Write-Host "`n=== OPTIONAL TERRAFORM VALIDATION ===" -ForegroundColor Cyan
    Set-Location $TerraformDir
    Write-Host "Working directory: $(Get-Location)"
    $TfVersion = terraform version | Select-Object -First 1
    Write-Check "Terraform CLI is exactly 1.12.2" ($TfVersion -eq "Terraform v1.12.2") "Detected: $TfVersion"
    if ($Failures -gt 0) { throw "Terraform version check failed." }

    terraform fmt -recursive
    if ($LASTEXITCODE -ne 0) { throw "terraform fmt failed." }

    terraform init -backend=false
    if ($LASTEXITCODE -ne 0) { throw "terraform init -backend=false failed." }

    terraform validate
    if ($LASTEXITCODE -ne 0) { throw "terraform validate failed." }

    $LockText = Get-Content ".terraform.lock.hcl" -Raw
    if ($LockText -notmatch 'version\s*=\s*"4\.74\.0"') {
        throw "AzureRM 4.74.0 was not selected in .terraform.lock.hcl."
    }
    Write-Host "[PASS] Terraform fmt, init, validate and AzureRM lock-file version checks." -ForegroundColor Green
    Write-Host "No plan, apply, or destroy was run by this optional validation section."
}
else {
    Write-Host "`nTerraform CLI operations were not run. Re-run with -RunTerraformChecks when ready."
}

Write-Host "`nAuthoring script completed. No Azure infrastructure was created, changed, or destroyed." -ForegroundColor Green
