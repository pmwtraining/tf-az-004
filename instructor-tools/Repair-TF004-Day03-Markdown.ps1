Set-Location (Split-Path $PSScriptRoot -Parent)

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "PMWI TERRAFORM 004 - DAY 03 MARKDOWN REPAIR AND CHECK" -ForegroundColor Cyan
Write-Host "Repairs the three canonical module READMEs and the Day 03 schedule."
Write-Host "Creates timestamped backups before changing any existing file."
Write-Host ""

$repoRoot = (Get-Location).Path
$day03Root = Join-Path $repoRoot "Day03-Configuration-Networking-and-Modules"
$evidenceRoot = Join-Path $repoRoot "_evidence"

$targets = [ordered]@{
    "Module12" = Join-Path $day03Root "12-Virtual-Networks-and-Subnets/README.md"
    "Module13" = Join-Path $day03Root "13-Network-Security-Groups-and-Firewall-Rules/README.md"
    "Module14" = Join-Path $day03Root "14-Connecting-VMs-to-Azure-Networks/README.md"
    "Schedule" = Join-Path $day03Root "DAY03-SCHEDULE.md"
}

foreach ($entry in $targets.GetEnumerator()) {
    if (-not (Test-Path -LiteralPath $entry.Value -PathType Leaf)) {
        throw "Required target file is missing: $($entry.Value). No files have been changed."
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupRoot = Join-Path $evidenceRoot "Day03-Markdown-Repair-Backup-$timestamp"
New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null

foreach ($entry in $targets.GetEnumerator()) {
    $backupName = "$($entry.Key)-README-or-SCHEDULE.md"
    Copy-Item -LiteralPath $entry.Value -Destination (Join-Path $backupRoot $backupName)
}
Write-Host "[PASS] Backups created: $backupRoot" -ForegroundColor Green

$module12 = @'
# Module 12 — Virtual Networks and Subnets

> **Environment Configuration — REQUIRED**
>
> - Azure region: **Norway West (`norwaywest`)**
> - VM size baseline from Module 12 onward: **Standard DSv5 series**; a VM is not deployed in this module. Verify regional SKU availability before any later VM deployment.
> - Terraform CLI: **1.12.2**
> - AzureRM provider: **4.74.0**
> - Terraform state: **Local**
> - Resource scope: **The assigned student resource group only**

## Status

Canonical module outline repaired. The Terraform lab implementation, shell workflows and provider lock file must be authored and validated before this module is considered release-ready.

## Purpose

Design an Azure virtual network address space and divide it into appropriately sized, non-overlapping subnets. Understand CIDR notation, address allocation, subnet boundaries and network segmentation.

## Estimated duration

**60 minutes — core practical lab.**

Prioritise the network design, Terraform configuration, validation and plan interpretation. Deployment is optional and requires explicit instructor authorisation. Protect the Day 03 revision session.

## Learning objectives

By the end of this lab, students should be able to:

1. Explain the purpose of an Azure virtual network and its address space.
2. Interpret CIDR prefixes and identify subnet address ranges.
3. Design a virtual network containing multiple non-overlapping subnets.
4. Reference the assigned student resource group without creating or deleting it.
5. Use Terraform resource references to associate subnets with their parent virtual network.
6. Explain the resources and changes shown in a Terraform plan.

## Prerequisites

- Complete Modules 10 and 11.
- Know the assigned student resource group and active classroom subscription.
- Be familiar with Terraform variables, resource references, `init`, `validate` and `plan`.
- Have access to Azure Cloud Shell and the course repository.

## Environment and safety

1. Use the classroom subscription named **Terraform**.
2. Verify Terraform CLI is exactly **1.12.2**.
3. Use AzureRM provider **4.74.0**.
4. Set the location to `norwaywest`.
5. Use only the assigned student resource group.
6. Keep state local. Do not configure an Azure Storage backend in this module.
7. Do not commit `terraform.tfvars`, state files, saved plan files, credentials or the `.terraform/` directory.
8. Do not create, modify or delete shared classroom resources.
9. Do not run `terraform apply` or `terraform destroy` without explicit instructor authorisation.

## Proposed network design

Use a VNet address space of `10.40.0.0/16` for the worked example. Create two non-overlapping subnets:

| Subnet | Example CIDR | Intended use |
|---|---|---|
| `snet-application` | `10.40.1.0/24` | Application workloads |
| `snet-data` | `10.40.2.0/24` | Data-tier workloads |

Students must explain why both subnet ranges are contained within the VNet address space and do not overlap. The instructor may substitute an unused address range if the example conflicts with the classroom environment.

## Bash workflow

Bash instructions and any reusable Bash helper belong in `bash/`. The finished workflow must be independently tested in Azure Cloud Shell Bash. Keep Bash commands separate from PowerShell instructions.

## PowerShell workflow

PowerShell instructions and any reusable PowerShell helper belong in `powershell/`. The finished workflow must be independently tested in PowerShell 7. Keep PowerShell commands separate from Bash instructions.

## Terraform configuration

Terraform configuration belongs in `terraform/`.

Required baseline:

- Terraform constraint: `required_version = "= 1.12.2"`.
- Provider source: `hashicorp/azurerm`.
- AzureRM provider constraint: `version = "= 4.74.0"`.
- Provider registration behaviour: use the course-standard provider configuration.
- Azure location: `norwaywest`.
- Use variables for the location, resource group, VNet address space and subnet prefixes.
- Reference the existing assigned resource group; do not create it.
- Generate and retain `.terraform.lock.hcl`.
- Do not commit real `terraform.tfvars`, state files, plan files, credentials or `.terraform/`.

## Exercises

1. Verify the active subscription, Terraform version and assigned resource group.
2. Inspect the VNet address space `10.40.0.0/16` and explain the CIDR prefix.
3. Define a VNet in Norway West using variables.
4. Create the two non-overlapping subnets shown in the proposed design.
5. Use Terraform references rather than hard-coded parent resource identifiers.
6. Run `terraform fmt -check`, initialise the working directory, validate the configuration and create a plan.
7. Explain the planned resources, subnet boundaries and address allocations.
8. Review the plan with the instructor. Apply only if explicitly authorised.

## Validation and evidence

The authored lab must pass:

- `terraform fmt -check`
- `terraform init -backend=false -input=false`
- `terraform validate -no-color`
- A plan using the assigned student configuration, where appropriate.
- Verification that the lock file selects AzureRM `4.74.0`.
- Independent Bash and PowerShell workflow checks.
- A check that all planned resources remain within the assigned student resource group.

Capture only meaningful evidence: the completed address design, key Terraform configuration, and a successful validation/plan result. Avoid repetitive screenshots of generic command success.

A successful plan is not proof that resources have been deployed.

## Relationship to Module 13

Module 13 uses Azure data sources to look up the VNet and subnet created by this module. Because each module has its own local state, Module 12 must first be applied in an instructor-controlled environment, or equivalent instructor-prepared network resources must exist, before Module 13 can successfully read those resources from Azure. Do not let Module 13 manage the VNet or subnet again.

## Cleanup

If deployment is authorised, verify the proposed changes first. Cleanup must be limited to resources created by this module and must preserve the assigned resource group and resources belonging to other modules. Do not delete the resource group.

## Assessment

Students should be able to explain the VNet address space, calculate and justify subnet ranges, identify the Terraform resources and references, and interpret the plan.

## Certification alignment

Map the final authored exercises to the current Terraform Associate 004 exam objectives before course release. Do not claim an objective mapping until it has been checked.
'@

$module13 = @'
# Module 13 — Network Security Groups and Firewall Rules

> **Environment Configuration — REQUIRED**
>
> - Azure region: **Norway West (`norwaywest`)**
> - VM size baseline from Module 12 onward: **Standard DSv5 series**; a VM is not deployed in this module. Verify regional SKU availability before any later VM deployment.
> - Terraform CLI: **1.12.2**
> - AzureRM provider: **4.74.0**
> - Terraform state: **Local**
> - Resource scope: **The assigned student resource group only**

## Status

Canonical module outline repaired. The Terraform lab implementation, shell workflows and provider lock file must be authored and validated before this module is considered release-ready.

## Purpose

Control network traffic using Azure Network Security Groups (NSGs) and security rules. Understand rule direction, priority, protocol, source and destination matching, access settings, and subnet association.

## Estimated duration

**60 minutes — core practical lab.**

Prioritise rule design, Terraform validation and traffic-flow interpretation. Deployment is optional and requires explicit instructor authorisation. Protect the Day 03 revision session.

## Learning objectives

By the end of this lab, students should be able to:

1. Explain the role of an Azure Network Security Group.
2. Distinguish inbound and outbound security rules.
3. Interpret rule priority, protocol, source, destination and access settings.
4. Create explicit, narrowly scoped security rules using Terraform.
5. Explain how an NSG is associated with a subnet.
6. Evaluate the proposed configuration using Terraform plan.

## Prerequisites

- Complete Module 12.
- Understand private IP addressing and basic network traffic flow.
- Know the assigned student resource group and active classroom subscription.
- Understand that Module 12 network resources must exist in Azure for this module's data-source lookup.

## Environment and safety

1. Use the classroom subscription named **Terraform**.
2. Verify Terraform CLI is exactly **1.12.2**.
3. Use AzureRM provider **4.74.0**.
4. Set the location to `norwaywest`.
5. Use only the assigned student resource group.
6. Keep state local. Do not configure an Azure Storage backend in this module.
7. Do not commit `terraform.tfvars`, state files, saved plan files, credentials or the `.terraform/` directory.
8. Do not expose SSH, RDP or other management ports broadly to the internet.
9. Do not run `terraform apply` or `terraform destroy` without explicit instructor authorisation.

## State ownership and prerequisite resources

Module 12 owns the VNet and subnet resources in its own local state. Module 13 must not declare or manage those same VNet or subnet resources.

Module 13 uses Azure data sources to look up the existing VNet and subnet in the assigned student resource group. It owns only the NSG, its security rules and the subnet-to-NSG association in Module 13's local state.

**Important classroom dependency:** the Module 12 VNet and subnet must already exist in Azure for the data-source lookup to succeed. If students are not authorised to apply Module 12, the instructor must prepare the prerequisite network resources. A plan-only Module 12 exercise does not create Azure resources for Module 13 to discover.

## Bash workflow

Bash instructions and any reusable Bash helper belong in `bash/`. The finished workflow must be independently tested in Azure Cloud Shell Bash. Keep Bash commands separate from PowerShell instructions.

## PowerShell workflow

PowerShell instructions and any reusable PowerShell helper belong in `powershell/`. The finished workflow must be independently tested in PowerShell 7. Keep PowerShell commands separate from Bash instructions.

## Terraform configuration

Terraform configuration belongs in `terraform/`.

Required baseline:

- Terraform constraint: `required_version = "= 1.12.2"`.
- Provider source: `hashicorp/azurerm`.
- AzureRM provider constraint: `version = "= 4.74.0"`.
- Provider registration behaviour: use the course-standard provider configuration.
- Azure location: `norwaywest`.
- Use variables for the assigned resource group and resource names.
- Look up the Module 12 VNet and subnet using Azure data sources.
- Create an NSG, explicit security rules and `azurerm_subnet_network_security_group_association`.
- Do not declare the Module 12 VNet or subnet as managed resources in this module.
- Generate and retain `.terraform.lock.hcl`.
- Do not commit real `terraform.tfvars`, state files, plan files, credentials or `.terraform/`.

## Exercises

1. Verify the active subscription, Terraform version and assigned resource group.
2. Identify the existing Module 12 VNet and subnet in Azure.
3. Use Azure data sources to look up the existing VNet and subnet.
4. Create an NSG in the assigned student resource group.
5. Define a small, carefully scoped set of inbound rules with explicit priorities.
6. Inspect the default NSG rules and explain priority evaluation.
7. Associate the NSG with the existing subnet using `azurerm_subnet_network_security_group_association`.
8. Explain the intended inbound and outbound traffic behaviour.
9. Run formatting, initialisation, validation and plan. Apply only with instructor authorisation.

Do not create broad internet-facing management rules. Use a deliberately restricted source range for any management-rule demonstration, or use a non-deploying rule-analysis exercise.

## Validation and evidence

The authored lab must pass:

- `terraform fmt -check`
- `terraform init -backend=false -input=false`
- `terraform validate -no-color`
- A plan using the assigned student configuration and existing prerequisite network, where appropriate.
- Verification that the lock file selects AzureRM `4.74.0`.
- Independent Bash and PowerShell workflow checks.
- A check that all managed resources remain within the assigned student resource group.

Capture only meaningful evidence: the rule configuration and priorities, the subnet association, and a successful validation/plan result. Avoid repetitive screenshots of generic command success.

A successful plan is not proof that resources have been deployed.

## Relationship to Module 14

Module 14 reads the existing VNet, subnet and NSG using Azure data sources. It must not manage the VNet, subnet, NSG or association again. It creates only its own NIC and VM resources.

The NSG and association must exist in Azure before Module 14's data-source lookups can succeed. If deployment is not authorised, the instructor must prepare the prerequisite resources.

## Cleanup

If deployment is authorised, verify the proposed changes first. Cleanup must be limited to the NSG, rules and association created by this module. Preserve the VNet, subnet, assigned resource group and resources belonging to other modules.

## Assessment

Students should be able to explain NSG rule evaluation, priority, traffic direction, the subnet association and the separation of Terraform state ownership.

## Certification alignment

Map the final authored exercises to the current Terraform Associate 004 exam objectives before course release. Do not claim an objective mapping until it has been checked.
'@

$module14 = @'
# Module 14 — Connecting VMs to Azure Networks

> **Environment Configuration — REQUIRED**
>
> - Azure region: **Norway West (`norwaywest`)**
> - VM size: **Standard DSv5 series**; verify that the selected SKU is available in Norway West before deployment.
> - Terraform CLI: **1.12.2**
> - AzureRM provider: **4.74.0**
> - Terraform state: **Local**
> - Resource scope: **The assigned student resource group only**

## Status

Canonical module outline repaired. The Terraform lab implementation, shell workflows and provider lock file must be authored and validated before this module is considered release-ready.

## Purpose

Connect an Azure virtual machine to a segmented network through a network interface. Bring together VNets, subnets, NSGs, NICs and VMs while tracing Terraform resource dependencies.

## Estimated duration

**70 minutes — core practical lab; deployment only if authorised.**

Prioritise data-source lookups, NIC-to-subnet configuration, VM-to-NIC references, validation and plan interpretation. VM deployment is optional, requires explicit instructor authorisation and may incur charges.

## Learning objectives

By the end of this lab, students should be able to:

1. Explain how an Azure VM connects to a VNet through a network interface.
2. Identify the relationships between a VM, NIC, subnet, VNet and NSG.
3. Use Azure data sources to discover prerequisite network resources.
4. Use Terraform references to express dependencies between a NIC and VM.
5. Select an approved Standard DSv5-series VM size and understand regional SKU availability.
6. Interpret a Terraform plan and verify the intended network attachment.

## Prerequisites

- Complete Modules 12 and 13.
- Understand VNets, subnets, NSGs and security rules.
- Know the assigned student resource group and active classroom subscription.
- Understand that VM deployment can incur Azure charges.
- Ensure the Module 12 network and Module 13 NSG association exist in Azure, or use instructor-prepared equivalents.

## Environment and safety

1. Use the classroom subscription named **Terraform**.
2. Verify Terraform CLI is exactly **1.12.2**.
3. Use AzureRM provider **4.74.0**.
4. Set the location to `norwaywest`.
5. Select a suitable Standard DSv5-series SKU only after checking regional availability and classroom quota.
6. Use only the assigned student resource group.
7. Keep state local. Do not configure an Azure Storage backend in this module.
8. Do not commit `terraform.tfvars`, state files, saved plan files, credentials or the `.terraform/` directory.
9. Review cost implications before any VM deployment.
10. Do not run `terraform apply` or `terraform destroy` without explicit instructor authorisation.

## State ownership and prerequisite resources

Modules 12 and 13 own their respective network resources in separate local state files. Module 14 must not declare or manage those resources again.

Module 14 uses Azure data sources to look up the existing VNet, subnet and NSG in the assigned student resource group. It creates and manages only its own network interface and virtual machine resources.

**Important classroom dependency:** the VNet, subnet, NSG and subnet association must already exist in Azure for the data-source lookups to succeed. If students are not authorised to apply Modules 12 and 13, the instructor must prepare the prerequisite resources. A plan-only exercise does not create Azure resources for Module 14 to discover.

## Bash workflow

Bash instructions and any reusable Bash helper belong in `bash/`. The finished workflow must be independently tested in Azure Cloud Shell Bash. Keep Bash commands separate from PowerShell instructions.

## PowerShell workflow

PowerShell instructions and any reusable PowerShell helper belong in `powershell/`. The finished workflow must be independently tested in PowerShell 7. Keep PowerShell commands separate from Bash instructions.

## Terraform configuration

Terraform configuration belongs in `terraform/`.

Required baseline:

- Terraform constraint: `required_version = "= 1.12.2"`.
- Provider source: `hashicorp/azurerm`.
- AzureRM provider constraint: `version = "= 4.74.0"`.
- Provider registration behaviour: use the course-standard provider configuration.
- Azure location: `norwaywest`.
- Use variables for the assigned resource group, location, VM size and resource names.
- Use Azure data sources to look up the existing VNet, subnet and NSG.
- Create a NIC attached to the discovered subnet.
- Create a VM that references the NIC.
- Do not declare the VNet, subnet, NSG or subnet association as managed resources in this module.
- Generate and retain `.terraform.lock.hcl`.
- Do not commit real `terraform.tfvars`, state files, plan files, credentials or `.terraform/`.

## Exercises

1. Verify the active subscription, Terraform version and assigned resource group.
2. Look up the existing VNet, subnet and NSG using Azure data sources.
3. Create a network interface attached to the discovered subnet.
4. Configure a VM to use the NIC.
5. Select a suitable Standard DSv5-series size and explain the regional availability and quota checks required before deployment.
6. Use Terraform references to express the NIC-to-VM dependency.
7. Review the VM network configuration and explain how the subnet NSG controls traffic.
8. Run `terraform fmt -check`, initialise, validate and create a plan.
9. Explain the dependency chain and identify which resources this module owns.
10. Deploy only with explicit instructor authorisation. Review estimated costs first.

## Validation and evidence

The authored lab must pass:

- `terraform fmt -check`
- `terraform init -backend=false -input=false`
- `terraform validate -no-color`
- A plan using the assigned student configuration and existing prerequisite network, where appropriate.
- Verification that the lock file selects AzureRM `4.74.0`.
- Independent Bash and PowerShell workflow checks.
- A check that all managed resources remain within the assigned student resource group.
- A review of the selected VM SKU's regional availability and classroom quota before any deployment.

Capture only meaningful evidence: the data-source lookups, NIC-to-subnet configuration, VM-to-NIC reference, and successful validation/plan result. Avoid repetitive screenshots of generic command success.

A successful plan is not proof that resources have been deployed.

## Cleanup

If deployment is authorised, verify the proposed changes first. Cleanup must be limited to the NIC and VM created by this module. Preserve the VNet, subnet, NSG, subnet association, assigned resource group and resources belonging to other modules.

## Assessment

Students should be able to trace the VM-to-NIC-to-subnet-to-VNet relationship, explain NSG protection, identify implicit dependencies and interpret the Terraform plan.

## Certification alignment

Map the final authored exercises to the current Terraform Associate 004 exam objectives before course release. Do not claim an objective mapping until it has been checked.
'@

$schedule = @'
# Day 03 — Configuration, Networking and Modules

**Classroom hours:** 09:00–16:00
**Total duration:** 420 minutes (7 hours)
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
- **Module 13 — 60 minutes:** create an NSG, define a small set of carefully scoped rules, look up the existing subnet, associate the NSG and interpret rule priority and traffic flow.
- **Module 14 — 70 minutes:** look up the existing VNet, subnet and NSG; create a NIC and VM; inspect dependencies and review the plan. Azure deployment is not part of the timed core lab unless explicitly authorised and prepared.

## Delivery controls

1. Modules 10 and 11 are consolidation/revision sessions because their full labs are already complete.
2. Module 12 owns the VNet and subnet resources in its local state.
3. Module 13 discovers the existing VNet and subnet with Azure data sources. It owns the NSG, rules and subnet-to-NSG association; it must not manage the VNet or subnet again.
4. Module 14 discovers the existing VNet, subnet and NSG with Azure data sources. It creates only its own NIC and VM; it must not manage the network or NSG resources again.
5. These data-source dependencies require prerequisite resources to exist in Azure. If students are not authorised to apply Modules 12 and 13, the instructor must prepare equivalent resources before Modules 13 and 14. A plan-only lab does not create resources for later data sources to discover.
6. Use prepared student variables and the assigned resource group; avoid spending classroom time on account administration.
7. The core outcome for each module is a valid configuration and a reasoned Terraform plan. Deployment is optional and requires instructor authorisation.
8. If a lab overruns, defer optional deployment, extended troubleshooting and additional rule variations. Protect the 75-minute revision block.
9. Use the revision block for Terraform workflow, dependencies, lifecycle, variables, networking, state concepts and exam-style scenario questions.

## Environment baseline for Modules 12–14

- Terraform CLI: **1.12.2**
- AzureRM provider: **4.74.0**
- Azure region: **Norway West (`norwaywest`)**
- VM size: **Standard DSv5 series** for Module 14; verify a suitable SKU is available in the region and classroom quota before deployment.
- State: local in each module.
- Scope: assigned student resource group only.

## Instructor preparation

Before delivery, decide whether Modules 12 and 13 will be applied in the classroom or whether the instructor will prepare the prerequisite VNet, subnet and NSG resources. Verify the resource names and assigned resource groups used by the student data-source lookups. Do not assume that a successful plan in one module makes resources available to data sources in another module.

Do not deploy billable resources without the required authorisation. Keep any instructor-prepared resources within the intended classroom resource groups and apply the course cleanup controls.
'@

$documents = [ordered]@{}
$documents[$targets["Module12"]] = $module12
$documents[$targets["Module13"]] = $module13
$documents[$targets["Module14"]] = $module14
$documents[$targets["Schedule"]] = $schedule

foreach ($path in $documents.Keys) {
    Set-Content -LiteralPath $path -Value $documents[$path] -Encoding utf8
    Write-Host "[REPAIRED] $path" -ForegroundColor Green
}

Write-Host ""
Write-Host "RUNNING CONTENT AND STRUCTURE CHECKS" -ForegroundColor Cyan

$checks = New-Object System.Collections.Generic.List[object]

function Add-Check {
    param(
        [string]$Name,
        [bool]$Passed,
        [string]$Detail
    )
    $script:checks.Add([pscustomobject]@{
        Check = $Name
        Result = if ($Passed) { "PASS" } else { "FAIL" }
        Detail = $Detail
    }) | Out-Null
}

foreach ($entry in $targets.GetEnumerator()) {
    $content = Get-Content -LiteralPath $entry.Value -Raw

    Add-Check "$($entry.Key): file exists" (Test-Path -LiteralPath $entry.Value -PathType Leaf) $entry.Value
    Add-Check "$($entry.Key): Norway West identifier" ($content.Contains('norwaywest')) "Expected literal region identifier"
    Add-Check "$($entry.Key): Terraform version" ($content.Contains('1.12.2')) "Expected Terraform 1.12.2"
    Add-Check "$($entry.Key): AzureRM version" ($content.Contains('4.74.0')) "Expected AzureRM 4.74.0"
    Add-Check "$($entry.Key): local state stated" ($content -match '(?i)local') "Local state requirement"
    Add-Check "$($entry.Key): assigned resource group scope" ($content -match '(?i)assigned student resource group') "Student resource group scope"
    Add-Check "$($entry.Key): no broken newline-region token" (-not ($content -match 'Norway West\s*\(\s*orwaywest')) "Region text is not split or missing its first character"
    Add-Check "$($entry.Key): no obvious truncated Terraform token" (-not ($content -match '(?m)^\s*(erraform\.|equired_version|ash/|owershell/|erraform/)')) "No known damaged path or command prefixes"
}

Add-Check "Module 12: two subnet examples" ($module12.Contains('10.40.1.0/24') -and $module12.Contains('10.40.2.0/24')) "Two non-overlapping subnet examples included"
Add-Check "Module 13: data-source and association design" ($module13.Contains('data sources') -and $module13.Contains('azurerm_subnet_network_security_group_association')) "Existing subnet lookup and association documented"
Add-Check "Module 14: NIC and VM ownership" ($module14.Contains('network interface') -and $module14.Contains('virtual machine') -and $module14.Contains('data sources')) "NIC and VM created; network discovered"
Add-Check "Schedule: 75-minute revision block" ($schedule.Contains('75 minutes') -and $schedule.Contains('14:45–16:00')) "Protected revision block"
Add-Check "Schedule: total duration 420 minutes" ($schedule.Contains('420 minutes')) "Seven-hour classroom day"
Add-Check "Schedule: data-source prerequisites explained" ($schedule.Contains('plan-only lab does not create resources')) "Cross-module Azure resource dependency explained"

$requiredDirectories = @(
    "12-Virtual-Networks-and-Subnets/bash",
    "12-Virtual-Networks-and-Subnets/powershell",
    "12-Virtual-Networks-and-Subnets/terraform",
    "12-Virtual-Networks-and-Subnets/evidence",
    "13-Network-Security-Groups-and-Firewall-Rules/bash",
    "13-Network-Security-Groups-and-Firewall-Rules/powershell",
    "13-Network-Security-Groups-and-Firewall-Rules/terraform",
    "13-Network-Security-Groups-and-Firewall-Rules/evidence",
    "14-Connecting-VMs-to-Azure-Networks/bash",
    "14-Connecting-VMs-to-Azure-Networks/powershell",
    "14-Connecting-VMs-to-Azure-Networks/terraform",
    "14-Connecting-VMs-to-Azure-Networks/evidence"
)

foreach ($relative in $requiredDirectories) {
    $full = Join-Path $day03Root $relative
    Add-Check "Directory: $relative" (Test-Path -LiteralPath $full -PathType Container) $full
}

$checks | Format-Table -AutoSize

$failed = @($checks | Where-Object Result -eq "FAIL").Count
$passed = @($checks | Where-Object Result -eq "PASS").Count

$reportPath = Join-Path $evidenceRoot "Day03-Markdown-Repair-Check-$timestamp.txt"
$reportLines = @(
    "PMWI TERRAFORM 004 - DAY 03 MARKDOWN REPAIR CHECK"
    "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')"
    "Repository: $repoRoot"
    "Backup: $backupRoot"
    "PASS: $passed"
    "FAIL: $failed"
    ""
) + ($checks | ForEach-Object { "$($_.Result) | $($_.Check) | $($_.Detail)" })

Set-Content -LiteralPath $reportPath -Value $reportLines -Encoding utf8

Write-Host ""
Write-Host "CHECK SUMMARY" -ForegroundColor Cyan
Write-Host "PASS: $passed" -ForegroundColor Green
if ($failed -gt 0) {
    Write-Host "FAIL: $failed" -ForegroundColor Red
    Write-Host "Repair check failed. Review: $reportPath" -ForegroundColor Red
    throw "Day 03 Markdown repair completed with validation failures."
}

Write-Host "FAIL: 0" -ForegroundColor Green
Write-Host "Report: $reportPath"
Write-Host "Backup: $backupRoot"
Write-Host ""
Write-Host "REPAIR AND CHECK COMPLETED SUCCESSFULLY" -ForegroundColor Green
Write-Host "No Terraform commands, Azure operations, Git staging, commit or push were performed."
