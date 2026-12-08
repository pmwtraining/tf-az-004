Set-Location (Split-Path $PSScriptRoot -Parent)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "PMWI TERRAFORM 004 - DAY 03 NETWORKING CONSOLIDATION" -ForegroundColor Cyan
Write-Host "Non-destructive creation of canonical Modules 12-14 and Day 03 teaching timetable"
Write-Host ""

$repoRoot = (Split-Path $PSScriptRoot -Parent)
$canonicalRoot = Join-Path $repoRoot "Day03-Configuration-Networking-and-Modules"
$sourceRoot = Join-Path $repoRoot "Day03-Networking-and-Security"

if (-not (Test-Path -LiteralPath (Join-Path $repoRoot ".git"))) {
    throw "Repository root not found: $repoRoot"
}
if ((git -C $repoRoot branch --show-current).Trim() -ne "dev") {
    throw "Expected branch 'dev'. No changes made."
}
if (-not (Test-Path -LiteralPath $canonicalRoot)) {
    throw "Canonical Day 03 directory not found. No changes made."
}
if (-not (Test-Path -LiteralPath $sourceRoot)) {
    throw "Networking source directory not found. No changes made."
}

$sourceModules = @(
    "10-Virtual-Networks",
    "11-Subnets",
    "12-Network-Security-Groups",
    "13-Network-Security-and-Firewall-Rules",
    "14-Connecting-VMs-to-Azure-Networks"
)
foreach ($source in $sourceModules) {
    if (-not (Test-Path -LiteralPath (Join-Path $sourceRoot $source))) {
        throw "Expected source scaffold missing: $source. No changes made."
    }
}

$modules = @(
    @{
        Name = "12-Virtual-Networks-and-Subnets"
        Title = "Module 12 - Virtual Networks and Subnets"
        Duration = "60 minutes (core practical lab)"
        Purpose = "Design an Azure virtual network address space and divide it into appropriately sized subnets. Understand CIDR notation, address allocation, subnet boundaries and how subnets provide network segmentation."
        Objectives = @(
            "Explain the purpose of an Azure virtual network and its address space.",
            "Interpret CIDR prefixes and calculate usable address ranges.",
            "Design a virtual network containing multiple non-overlapping subnets.",
            "Reference the assigned student resource group without creating or deleting it.",
            "Use Terraform references to connect subnet resources to their parent virtual network.",
            "Validate the proposed network configuration with Terraform."
        )
        Prerequisites = @(
            "Complete Modules 10 and 11.",
            "Know the assigned student resource group and active Terraform subscription.",
            "Be familiar with Terraform variables, resource references, init, validate and plan."
        )
        Exercises = @(
            "Inspect the proposed address space and explain the selected CIDR prefix.",
            "Define a virtual network in Norway West using variables for the address space and location.",
            "Create at least two non-overlapping subnets within the virtual network address space.",
            "Use Terraform references rather than hard-coded parent resource identifiers.",
            "Run terraform fmt, init, validate and plan; explain the planned resources and address allocations.",
            "Review the plan with the instructor. Apply only if explicitly authorised."
        )
        Evidence = @(
            "| M12-01 | Network design and CIDR allocation | VNet address space and subnet ranges are visible and non-overlapping. |",
            "| M12-02 | Terraform network configuration | VNet and subnet resources use variables and resource references. |",
            "| M12-03 | Terraform validation and plan | Successful validation and an understandable proposed plan. |",
            "| M12-04 | Azure network verification (if authorised) | Deployed VNet and subnet configuration in the assigned student resource group. |"
        )
    },
    @{
        Name = "13-Network-Security-Groups-and-Firewall-Rules"
        Title = "Module 13 - Network Security Groups and Firewall Rules"
        Duration = "60 minutes (core practical lab)"
        Purpose = "Control network traffic using Azure Network Security Groups (NSGs) and security rules. Understand rule direction, priority, protocol, source and destination matching, and subnet or network-interface association."
        Objectives = @(
            "Explain the role of an Azure Network Security Group.",
            "Distinguish inbound and outbound security rules.",
            "Interpret rule priority, protocol, source, destination and access settings.",
            "Create explicit, narrowly scoped security rules using Terraform.",
            "Associate an NSG with a subnet and understand the implications of association.",
            "Evaluate the resulting configuration using Terraform plan."
        )
        Prerequisites = @(
            "Complete Module 12 or have an instructor-provided virtual network and subnet.",
            "Understand private IP addressing and basic network traffic flow.",
            "Know the assigned student resource group and active Terraform subscription."
        )
        Exercises = @(
            "Create an NSG in the assigned student resource group.",
            "Define a minimal inbound rule set with explicit priorities and narrowly scoped sources.",
            "Review default NSG rules and explain how priority affects evaluation.",
            "Look up the Module 12 subnet using an Azure data source and associate the NSG with it. Do not manage the same subnet from two independent local state files.",
            "Create or inspect an outbound rule and explain its purpose.",
            "Run Terraform formatting, initialisation, validation and plan; explain which traffic is permitted or denied.",
            "Do not expose management ports broadly to the internet. Apply only with instructor authorisation."
        )
        Evidence = @(
            "| M13-01 | NSG rule design | Rule direction, priority, protocol, source, destination and action are visible. |",
            "| M13-02 | Terraform NSG configuration | NSG, security rules and subnet association are shown. |",
            "| M13-03 | Terraform validation and plan | Successful validation and a plan showing the intended security configuration. |",
            "| M13-04 | Azure NSG verification (if authorised) | NSG rules and subnet association in the assigned student resource group. |"
        )
    },
    @{
        Name = "14-Connecting-VMs-to-Azure-Networks"
        Title = "Module 14 - Connecting VMs to Azure Networks"
        Duration = "70 minutes (core practical lab; deployment only if authorised)"
        Purpose = "Bring together virtual networks, subnets, network interfaces and NSG controls to connect an Azure virtual machine to a segmented network. Trace Terraform resource dependencies and verify the resulting network configuration."
        Objectives = @(
            "Explain how a VM connects to an Azure virtual network through a network interface.",
            "Identify the relationship between a VM, NIC, subnet, VNet and NSG.",
            "Use Terraform references to build the required dependency chain.",
            "Select an approved Standard DSv5-series VM size and understand regional SKU availability.",
            "Configure a VM network interface on the intended subnet.",
            "Interpret a Terraform plan and verify network attachment."
        )
        Prerequisites = @(
            "Complete Modules 12 and 13.",
            "Understand the purpose of a VNet, subnet, NSG and security rule.",
            "Know the assigned student resource group and active Terraform subscription.",
            "Understand that VM deployment can incur Azure charges and requires instructor approval."
        )
        Exercises = @(
            "Review the VNet, subnet and NSG configuration from the previous modules.",
            "Use Azure data sources to look up the existing VNet, subnet and NSG from the assigned student resource group; do not manage the same resources from multiple independent local state files.",
            "Create a network interface attached to the selected subnet.",
            "Configure a VM to use the network interface and an approved Standard DSv5-series size.",
            "Use resource references to express dependencies between the network interface and VM.",
            "Review the VM network configuration and identify the effective subnet and NSG controls.",
            "Run terraform fmt, init, validate and plan. Explain the dependency order and expected resources.",
            "Deploy only with explicit instructor authorisation; verify the VM NIC and network attachment in Azure.",
            "Review estimated costs and remove only resources created by this module when cleanup is authorised."
        )
        Evidence = @(
            "| M14-01 | End-to-end network architecture | VM, NIC, subnet, VNet and NSG relationships are clear. |",
            "| M14-02 | Terraform network interface and VM configuration | NIC-to-subnet and VM-to-NIC references are visible. |",
            "| M14-03 | Terraform validation and plan | Valid configuration and understandable dependency-aware plan. |",
            "| M14-04 | Azure VM network verification (if authorised) | VM NIC, subnet and NSG attachment are verified in Azure. |",
            "| M14-05 | Cost and cleanup review (if deployed) | Module resources are identified and cleanup is confirmed without affecting shared resources. |"
        )
    }
)

foreach ($module in $modules) {
    $target = Join-Path $canonicalRoot $module.Name
    if (Test-Path -LiteralPath $target) {
        throw "Destination already exists: $target. To protect existing work, the script has stopped before creating any module."
    }
}
$schedulePath = Join-Path $canonicalRoot "DAY03-SCHEDULE.md"
if (Test-Path -LiteralPath $schedulePath) {
    throw "Day 03 schedule already exists: $schedulePath. To protect existing work, the script has stopped before creating anything."
}

$created = [System.Collections.Generic.List[string]]::new()

try {
    foreach ($module in $modules) {
        $target = Join-Path $canonicalRoot $module.Name
        foreach ($folder in @("bash", "powershell", "terraform", "evidence")) {
            New-Item -ItemType Directory -Path (Join-Path $target $folder) -Force | Out-Null
        }

        $objectives = ($module.Objectives | ForEach-Object -Begin { $i = 0 } -Process { $i++; "$i. $_" }) -join "`n"
        $prerequisites = ($module.Prerequisites | ForEach-Object { "- $_" }) -join "`n"
        $exercises = ($module.Exercises | ForEach-Object -Begin { $i = 0 } -Process { $i++; "$i. $_" }) -join "`n"

        $readme = @"
# $($module.Title)

> **Environment Configuration — REQUIRED**
>
> - Azure region: **Norway West (`norwaywest`)**
> - VM size from Module 12 onward: **Standard DSv5 series** (select an approved SKU and verify availability in Norway West before deployment)
> - Terraform CLI: **1.12.2**
> - AzureRM provider: **4.74.0**
> - State: **Local** for this module
> - Scope: The assigned student resource group only

## Status

Scaffold prepared for instructor authoring and validation. The consolidation creates the canonical module structure and learning outline; it does not claim that the Terraform lab implementation has been authored or tested.

## Purpose

$($module.Purpose)

## Estimated duration

**$($module.Duration)**

The duration is a classroom timebox. Prioritise the core learning outcomes, Terraform validation and plan review. Treat deployment and extended troubleshooting as instructor-led extensions only where time and authorisation permit.

## Learning objectives

$objectives

## Prerequisites

$prerequisites

## Student environment and safety

1. Open Azure Cloud Shell and select either Bash or PowerShell.
2. Verify Terraform CLI version **1.12.2**.
3. Verify the active Azure subscription is the classroom **Terraform** subscription.
4. Confirm the assigned student resource group before working.
5. Keep Terraform state local for this exercise. Do not configure remote state here.
6. Keep `terraform.tfvars`, state files, plan files, credentials and `.terraform/` out of Git.
7. Use only the assigned student resource group. Do not create, modify or delete shared classroom resources.
8. Review cost implications before any VM or other billable resource is deployed.

## Bash instructions

Student commands and automation belong in `bash/`. Provide a complete, independently tested Bash workflow. Do not mix PowerShell syntax into these instructions.

## PowerShell instructions

Student commands and automation belong in `powershell/`. Provide a complete, independently tested PowerShell workflow. Do not mix Bash syntax into these instructions.

## Terraform configuration

Terraform files belong in `terraform/`.

Required baseline:

- `required_version = "= 1.12.2"`
- AzureRM provider source: `hashicorp/azurerm`
- AzureRM provider version: `= 4.74.0`
- Azure region: `norwaywest`
- Generate and commit `.terraform.lock.hcl`.
- Use variables and the assigned student resource group.
- Do not commit real `terraform.tfvars`, state files, plan files or credentials.

## Exercises

$exercises

## Validation

At minimum, the authored lab must pass:

- `terraform fmt -check`
- `terraform init -backend=false -input=false`
- `terraform validate -no-color`
- `terraform plan` using the assigned student configuration, where appropriate
- Lock-file verification for AzureRM 4.74.0
- Independent Bash and PowerShell workflow checks

A successful plan is not proof that resources have been deployed.

## Deployment and cleanup

**Do not run `terraform apply` or `terraform destroy` unless explicitly authorised by the instructor.**

If deployment is authorised, verify the proposed changes first. Cleanup must be limited to resources created by this module and must preserve the student resource group and resources belonging to other modules.

## Assessment

Students should be able to explain the design choices, identify the relevant Terraform resources and references, interpret the plan, and demonstrate the intended Azure configuration where deployment has been authorised.

## Certification alignment

Instructor to map the final authored exercises to the relevant Terraform Associate 004 objectives and confirm the mapping against the current exam objectives before release.
"@

        $screenshotRows = $module.Evidence -join "`n"
        $screenshots = @"
# $($module.Title) — Screenshot Evidence

Capture only genuine evidence of a new learning point, important configuration decision, practical outcome or meaningful validation result. Avoid repeating generic environment screenshots already captured in earlier modules.

| ID | Evidence | Expected result |
|---|---|---|
$screenshotRows

## Evidence rules

- Store screenshots in this module's `evidence/` directory.
- Use genuine screenshots from the student environment.
- Keep commands, relevant configuration and results readable.
- Redact credentials, tokens, subscription-sensitive details and secrets.
- Do not capture real `terraform.tfvars` contents.
- Do not deploy resources solely to obtain screenshots.
- Mark conditional Azure/deployment evidence as not applicable when no deployment is authorised.
"@

        Set-Content -LiteralPath (Join-Path $target "README.md") -Value $readme -Encoding utf8
        Set-Content -LiteralPath (Join-Path $target "SCREENSHOTS.md") -Value $screenshots -Encoding utf8
        $created.Add($target)
        Write-Host "CREATED: $($module.Name)" -ForegroundColor Green
    }
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Some new destination folders may have been created. Existing source directories were not changed."
    throw
}

$schedule = @"
# Day 03 — Configuration, Networking and Modules

**Classroom hours:** 09:00–16:00
**Total day:** 7 hours
**Protected revision and exam-practice time:** 75 minutes

## Instructor timetable

| Time | Duration | Session |
|---|---:|---|
| 09:00–09:15 | 15 min | Welcome, objectives, environment check and recap |
| 09:15–09:45 | 30 min | Module 10 — Resource Dependencies (focused recap and graph interpretation) |
| 09:45–10:20 | 35 min | Module 11 — Lifecycle Meta-Arguments (focused recap and plan interpretation) |
| 10:20–10:35 | 15 min | Morning break |
| 10:35–11:35 | 60 min | Module 12 — Virtual Networks and Subnets |
| 11:35–12:35 | 60 min | Module 13 — Network Security Groups and Firewall Rules |
| 12:35–13:20 | 45 min | Lunch |
| 13:20–14:30 | 70 min | Module 14 — Connecting VMs to Azure Networks |
| 14:30–14:45 | 15 min | Afternoon break |
| 14:45–16:00 | 75 min | Revision, exam-style questions, knowledge gaps and practical consolidation |

## Lab timeboxes

- **Module 10 — 30 minutes:** revisit implicit and explicit dependencies, inspect the graph and interpret the plan. Do not repeat the full lab from scratch.
- **Module 11 — 35 minutes:** revisit lifecycle meta-arguments, focus on when each is appropriate and interpret the isolated demonstration plans. Do not repeat the full lab from scratch.
- **Module 12 — 60 minutes:** design a VNet address space, create two subnets, run format/init/validate/plan and explain CIDR choices.
- **Module 13 — 60 minutes:** create an NSG, define a small set of carefully scoped rules, associate it with a subnet and interpret rule priority and traffic flow.
- **Module 14 — 70 minutes:** connect a NIC to the subnet, associate the VM with the NIC, inspect dependencies and review the plan. Azure deployment is not part of the timed core lab unless explicitly authorised and already prepared.

## Delivery controls

1. Modules 10 and 11 are consolidation/revision sessions because their full labs are already complete.
2. Modules 12 and 13 should build on the same network design. Module 13 should discover the existing subnet with a data source rather than manage it again in a separate local state.
3. Module 14 should discover the existing VNet, subnet and NSG with data sources, then create only its own NIC and VM resources. Never manage the same Azure resource from multiple independent local state files.
4. Use prepared student variables and the assigned resource group; avoid spending classroom time on account administration.
5. The core outcome for each module is a valid configuration and a reasoned Terraform plan. Deployment is optional and requires instructor authorisation.
6. If a lab overruns, defer optional deployment, extended troubleshooting and additional rule variations. Protect the 75-minute revision block.
7. Use the revision block for Terraform workflow, dependencies, lifecycle, variables, networking, state concepts and exam-style scenario questions.

## Environment baseline for Modules 12–14

- Terraform CLI: **1.12.2**
- AzureRM provider: **4.74.0**
- Azure region: **Norway West (`norwaywest`)**
- VM size: **Standard DSv5 series** (verify a suitable SKU is available in the region before any deployment)
- State: local
- Scope: assigned student resource group only

"@
Set-Content -LiteralPath $schedulePath -Value $schedule -Encoding utf8
$created.Add($schedulePath)

Write-Host ""
Write-Host "CONSOLIDATION STRUCTURE CREATED" -ForegroundColor Green
Write-Host "The five original source scaffold directories have been left untouched."
Write-Host "Modules 10 and 11 have not been modified."
Write-Host "No Terraform commands, Azure operations, Git staging, commit or push were performed."
Write-Host ""
Write-Host "Created module paths and schedule:"
$created | ForEach-Object { Write-Host " - $_" }

Write-Host ""
Write-Host "Review the new files and run the repository audit before any Git operation."
Write-Host "Git status:"
git -C $repoRoot status --short
