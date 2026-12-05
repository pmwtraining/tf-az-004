# INSTRUCTOR SCRIPT — PMWI Terraform Associate 004, Module 10
# Creates Module 10 lab materials only. It does not deploy Azure resources.

# FIRST EXECUTABLE COMMAND: enter the canonical course repository.
Set-Location "/usr/csuser/clouddrive/tf-az-004"

$ErrorActionPreference = "Stop"
$RepoRoot = (Get-Location).Path
$ModulePath = Join-Path $RepoRoot "Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies"

Write-Host "Working directory: $RepoRoot" -ForegroundColor Green
if (-not (Test-Path (Join-Path $RepoRoot ".git"))) { throw "Expected Git repository not found." }
if (Test-Path $ModulePath) { throw "Module 10 directory already exists. Stopping to avoid overwriting existing work: $ModulePath" }

$TF = Join-Path $ModulePath "terraform"
$Bash = Join-Path $ModulePath "bash"
$PS = Join-Path $ModulePath "powershell"
New-Item -ItemType Directory -Force -Path $TF, $Bash, $PS | Out-Null

$Files = [ordered]@{}

$Files["terraform/versions.tf"] = @'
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

$Files["terraform/provider.tf"] = @'
provider "azurerm" {
  features {}
  subscription_id                 = var.subscription_id
  resource_provider_registrations = "none"
}
'@

$Files["terraform/variables.tf"] = @'
variable "subscription_id" {
  description = "Azure subscription ID used for this student lab."
  type        = string
  sensitive   = true
}

variable "resource_group_name" {
  description = "Existing student resource group; this lab does not create or delete it."
  type        = string
  default     = "rg-tf004-student01"
}

variable "location" {
  description = "Azure region for Module 10."
  type        = string
  default     = "uksouth"
  validation {
    condition     = var.location == "uksouth"
    error_message = "Module 10 is designed for uksouth."
  }
}

variable "name_prefix" {
  description = "Prefix for Module 10 network resources."
  type        = string
  default     = "tf004-m10"
  validation {
    condition     = can(regex("^[a-z0-9-]{3,18}$", var.name_prefix))
    error_message = "Use 3-18 lowercase letters, digits, or hyphens."
  }
}

variable "vnet_address_space" {
  description = "Virtual network address space."
  type        = string
  default     = "10.100.0.0/16"
}

variable "subnet_address_prefix" {
  description = "Subnet address prefix."
  type        = string
  default     = "10.100.1.0/24"
}
'@

$Files["terraform/main.tf"] = @'
data "azurerm_resource_group" "student" {
  name = var.resource_group_name
}

resource "azurerm_virtual_network" "lab" {
  name                = "${var.name_prefix}-vnet"
  location            = var.location
  resource_group_name = data.azurerm_resource_group.student.name
  address_space       = [var.vnet_address_space]

  tags = {
    Course = "TF-004"
    Lab    = "10-Resource-Dependencies"
  }
}

resource "azurerm_subnet" "lab" {
  name                 = "${var.name_prefix}-subnet"
  resource_group_name  = data.azurerm_resource_group.student.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.subnet_address_prefix]
}

resource "azurerm_network_security_group" "lab" {
  name                = "${var.name_prefix}-nsg"
  location            = data.azurerm_resource_group.student.location
  resource_group_name = data.azurerm_resource_group.student.name

  security_rule {
    name                       = "AllowVnetInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  tags = {
    Course = "TF-004"
    Lab    = "10-Resource-Dependencies"
  }
}

resource "azurerm_subnet_network_security_group_association" "lab" {
  subnet_id                 = azurerm_subnet.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_network_interface" "lab" {
  name                = "${var.name_prefix}-nic"
  location            = data.azurerm_resource_group.student.location
  resource_group_name = data.azurerm_resource_group.student.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
  }

  # The subnet_id reference creates an implicit dependency on the subnet.
  # This explicit dependency waits for the subnet/NSG association as well.
  depends_on = [
    azurerm_subnet_network_security_group_association.lab
  ]

  tags = {
    Course = "TF-004"
    Lab    = "10-Resource-Dependencies"
  }
}
'@

$Files["terraform/outputs.tf"] = @'
output "resource_group_name" {
  description = "Existing student resource group."
  value       = data.azurerm_resource_group.student.name
}

output "virtual_network_name" {
  description = "Module 10 virtual network."
  value       = azurerm_virtual_network.lab.name
}

output "subnet_id" {
  description = "Module 10 subnet resource ID."
  value       = azurerm_subnet.lab.id
}

output "network_security_group_name" {
  description = "Module 10 network security group."
  value       = azurerm_network_security_group.lab.name
}

output "network_interface_name" {
  description = "Module 10 network interface."
  value       = azurerm_network_interface.lab.name
}

output "network_interface_private_ip" {
  description = "Private IP address allocated to the network interface."
  value       = azurerm_network_interface.lab.private_ip_address
}
'@

$Files["terraform/terraform.tfvars.example"] = @'
subscription_id      = "00000000-0000-0000-0000-000000000000"
resource_group_name = "rg-tf004-student01"
location            = "uksouth"
name_prefix         = "tf004-m10"
'@

$Files["README.md"] = @'
# Module 10 – Resource Dependencies and `depends_on`

## Purpose
Learn how Terraform builds a dependency graph and determines resource operation order. Compare implicit dependencies created by references with explicit dependencies declared using `depends_on`.

## Learning outcomes
Students will be able to:
1. Explain implicit and explicit dependencies.
2. Identify dependencies created by resource references.
3. Inspect a Terraform dependency graph.
4. Explain when an explicit dependency is justified.
5. Interpret dependency order during create and destroy operations.

## Baseline
- Terraform CLI **1.12.2** (`required_version = "= 1.12.2"`).
- AzureRM provider **4.74.0**.
- Region `uksouth`.
- Existing student resource group (default `rg-tf004-student01`).
- Local state; no remote backend.
- This lab does not create or delete the student resource group.

## Architecture
The lab defines a virtual network, subnet, network security group, subnet/NSG association, and an unattached network interface. It does not create a VM or public IP.

```text
Existing student resource group (data source)
       |                         |
       v                         v
Virtual network             Network security group
       |
       v
     Subnet
       |                         |
       +------> Subnet/NSG association
                              |
                              | explicit depends_on
                              v
                       Network interface
```

The NIC has an implicit dependency on the subnet through `subnet_id`. Its explicit `depends_on` also makes it wait for the subnet/NSG association.

## Student setup
1. Open Azure Cloud Shell and select PowerShell or Bash.
2. Confirm the assigned student subscription and resource group.
3. Copy `terraform/terraform.tfvars.example` to `terraform/terraform.tfvars`.
4. Enter the correct subscription ID. Never commit the real `terraform.tfvars`.
5. Follow the matching shell instructions in `powershell/` or `bash/`.

## Exercises

### 1. Identify implicit dependencies
Inspect `terraform/main.tf`. Find:
- The virtual network reference in the subnet.
- The subnet and NSG references in the association.
- The subnet reference in the NIC.

Explain how these references create dependency edges without `depends_on`.

### 2. Inspect the dependency graph
From the `terraform` directory, run:
```shell
terraform init
terraform validate
terraform graph
```
Inspect the DOT output. Render it with Graphviz if available.

### 3. Identify the explicit dependency
Inspect the NIC resource. Explain why it depends explicitly on the subnet/NSG association instead of repeating the subnet dependency already inferred from `subnet_id`.

### 4. Compare graph behavior
Temporarily comment out the NIC `depends_on` block, run `terraform graph`, and compare the graph. Restore the original block. Do not apply the modified configuration.

### 5. Plan and explain
Run `terraform plan`. Explain the proposed operations and their dependency ordering. A plan does not prove that Azure resources have been created.

### 6. Optional deployment
Only with instructor authorization, run `terraform apply`. Inspect the Module 10 resources in Azure Portal.

### 7. Cleanup
Only with instructor authorization, review a destroy plan and remove Module 10 resources. Preserve the student resource group and resources belonging to other modules.

## Key teaching point
Terraform infers dependencies from references such as `subnet_id = azurerm_subnet.lab.id`. Use `depends_on` only for hidden dependencies Terraform cannot infer from expressions. Unnecessary explicit dependencies can make plans more conservative and reduce parallelism.

## Assessment
Students explain the dependency chain, identify implicit and explicit edges, interpret the graph, and justify the explicit dependency.

## Certification mapping
- **4b** – Use references between resources.
- **4f** – Understand resource dependencies.
- **3a–3d** – Core workflow: initialize, validate, plan, and interpret configuration.

This lab does not claim coverage of lifecycle rules, custom conditions, preconditions/postconditions, Vault, ephemeral values, or write-only arguments.
'@

$Files["SCREENSHOTS.md"] = @'
# Module 10 – Screenshot Evidence Checklist

Do not include passwords, tokens, private keys, or real `terraform.tfvars` contents.

| ID | Evidence | Expected result |
|---|---|---|
| M10-01 | Working directory | Module 10 Terraform directory |
| M10-02 | Terraform version | Terraform v1.12.2 |
| M10-03 | `terraform init` | AzureRM 4.74.0 selected |
| M10-04 | `.terraform.lock.hcl` | Provider selection and checksums |
| M10-05 | `terraform validate` | Configuration valid |
| M10-06 | `terraform graph` | DOT dependency graph generated |
| M10-07 | Graph explanation | Implicit and explicit edges identified |
| M10-08 | `terraform plan` | Expected Module 10 network resources proposed |
| M10-09 | Azure Portal (authorized apply only) | Module 10 resources visible |
| M10-10 | Cleanup (if deployed) | Module 10 resources removed; student RG preserved |
'@

$Files["bash/module10-student.sh"] = @'
#!/usr/bin/env bash
# STUDENT SCRIPT — Module 10
# FIRST EXECUTABLE COMMAND: enter the canonical course repository.
cd /usr/csuser/clouddrive/tf-az-004 || exit 1

set -euo pipefail
TF_DIR="/usr/csuser/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/terraform"
echo "Working directory: $(pwd)"
[[ -d "$TF_DIR" ]] || { echo "Module 10 directory not found: $TF_DIR" >&2; exit 1; }
cd "$TF_DIR"
echo "Terraform directory: $(pwd)"
terraform version
terraform init
terraform fmt -check
terraform validate
terraform graph > /tmp/tf004-module10-dependencies.dot
echo "Graph saved to /tmp/tf004-module10-dependencies.dot"
echo "Review the graph, then run terraform plan."
echo "This script does not apply or destroy infrastructure."
'@

$Files["powershell/module10-student.ps1"] = @'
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
'@

$Files["powershell/module10-instructor-checks.ps1"] = @'
# INSTRUCTOR SCRIPT — Module 10 validation
# FIRST EXECUTABLE COMMAND: enter the canonical course repository.
Set-Location "/usr/csuser/clouddrive/tf-az-004"

$ErrorActionPreference = "Stop"
$TFPath = "/usr/csuser/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/terraform"
$TerraformBinary = "$HOME/bin/terraform-1.12.2/terraform"
Write-Host "Working directory: $((Get-Location).Path)" -ForegroundColor Green
if (-not (Test-Path $TFPath)) { throw "Module 10 Terraform directory missing." }
if (-not (Test-Path $TerraformBinary)) { throw "Terraform 1.12.2 binary not found: $TerraformBinary" }

$Checks = @(
    @{ Name = "Terraform 1.12.2 and AzureRM 4.74.0 pinned"; Test = {
        $v = Get-Content (Join-Path $TFPath "versions.tf") -Raw
        $v.Contains('required_version = "= 1.12.2"') -and $v.Contains('version = "= 4.74.0"')
    }},
    @{ Name = "Provider registration setting present"; Test = {
        (Get-Content (Join-Path $TFPath "provider.tf") -Raw).Contains('resource_provider_registrations = "none"')
    }},
    @{ Name = "Explicit dependency present"; Test = {
        $m = Get-Content (Join-Path $TFPath "main.tf") -Raw
        $m.Contains('depends_on = [') -and $m.Contains('azurerm_subnet_network_security_group_association.lab')
    }},
    @{ Name = "Student resource group read as data source"; Test = {
        (Get-Content (Join-Path $TFPath "main.tf") -Raw).Contains('data "azurerm_resource_group" "student"')
    }},
    @{ Name = "No resource group creation"; Test = {
        -not (Get-Content (Join-Path $TFPath "main.tf") -Raw).Contains('resource "azurerm_resource_group"')
    }},
    @{ Name = "No remote backend"; Test = {
        -not (Get-Content (Join-Path $TFPath "versions.tf") -Raw).Contains('backend "')
    }}
)
$Passed = 0
foreach ($Check in $Checks) {
    if (& $Check.Test) { Write-Host "PASS: $($Check.Name)" -ForegroundColor Green; $Passed++ }
    else { Write-Host "FAIL: $($Check.Name)" -ForegroundColor Red }
}
Write-Host "`n--- Terraform validation ---" -ForegroundColor Cyan
& $TerraformBinary version
& $TerraformBinary -chdir=$TFPath fmt -check -recursive
& $TerraformBinary -chdir=$TFPath init -backend=false
& $TerraformBinary -chdir=$TFPath validate
Write-Host "`nStatic checks: $Passed / $($Checks.Count) passed" -ForegroundColor Cyan
if ($Passed -ne $Checks.Count) { throw "One or more static checks failed." }
Write-Host "Module 10 checks completed. No Azure resources were deployed." -ForegroundColor Green
'@

foreach ($Entry in $Files.GetEnumerator()) {
    $Destination = Join-Path $ModulePath $Entry.Key
    Set-Content -Path $Destination -Value $Entry.Value -Encoding utf8
    Write-Host "Created: $Destination" -ForegroundColor DarkGreen
}

Write-Host "`nModule 10 files created." -ForegroundColor Green
Write-Host "No Terraform init, plan, apply, or destroy was run by this authoring script." -ForegroundColor Yellow
Write-Host "Next: run powershell/module10-instructor-checks.ps1." -ForegroundColor Cyan
