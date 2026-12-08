Set-Location "/home/student01"

$ErrorActionPreference = "Stop"

$RepoRoot = "/home/student01/clouddrive/tf-az-004"
$ModuleRelative = "Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks"
$ModuleRoot = Join-Path $RepoRoot $ModuleRelative
$TerraformRoot = Join-Path $ModuleRoot "terraform"
$EvidenceRoot = Join-Path $RepoRoot "_evidence"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$ReportPath = Join-Path $EvidenceRoot "Module14-Release-Verification-$Timestamp.txt"

$ResourceGroup = "rg-tf004-student01"
$VmName = "vm-tf004-student01"
$NicName = "nic-tf004-student01"
$VnetName = "vnet-tf004-student01"
$NsgName = "nsg-app-tf004-student01"
$SubscriptionId = "d7230ba9-236b-4c0e-a48d-d368f142477e"
$OriginUrl = "https://github.com/pmwtraining/tf-az-004.git"

function Stop-Release([string]$Message) {
    throw "RELEASE STOPPED: $Message"
}

function Invoke-AzJson {
    param([Parameter(Mandatory)][string[]]$AzArguments)
    $output = & az @AzArguments 2>&1
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        throw "Azure CLI command failed (exit $exitCode): $($output -join ' ')"
    }
    $text = $output -join "`n"
    if ([string]::IsNullOrWhiteSpace($text)) { return $null }
    return ($text | ConvertFrom-Json)
}

function Assert-AzureResourceAbsent {
    param(
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][string[]]$AzArguments
    )
    $output = & az @AzArguments 2>&1
    $exitCode = $LASTEXITCODE
    $message = $output -join "`n"
    if ($exitCode -eq 0) {
        Stop-Release "$Label still exists in Azure. No commit or push attempted."
    }
    if ($message -notmatch "ResourceNotFound|was not found|could not be found") {
        Stop-Release "Could not positively verify $Label is absent. Azure CLI returned: $message"
    }
    Write-Host "PASS: $Label is absent from Azure."
}

function Invoke-Git {
    param([Parameter(Mandatory)][string[]]$GitArguments)
    $output = & git @GitArguments 2>&1
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        throw "Git command failed: git $($GitArguments -join ' ')`n$($output -join "`n")"
    }
    return $output
}

Write-Host ""
Write-Host "============================================================"
Write-Host "1. RELEASE PREFLIGHT"
Write-Host "============================================================"

if (-not (Test-Path $RepoRoot)) { Stop-Release "Repository not found: $RepoRoot" }
if (-not (Test-Path $ModuleRoot)) { Stop-Release "Module 14 directory not found." }
if (-not (Test-Path $TerraformRoot)) { Stop-Release "Module 14 Terraform root not found." }

Set-Location $RepoRoot

$branch = (Invoke-Git @("branch", "--show-current") | Select-Object -First 1).Trim()
if ($branch -ne "dev") { Stop-Release "Expected branch dev; found '$branch'." }

$origin = (Invoke-Git @("remote", "get-url", "origin") | Select-Object -First 1).Trim()
if ($origin -ne $OriginUrl) { Stop-Release "Unexpected origin URL: $origin" }

# Ignore unrelated untracked files: they will not be staged. Stop only for tracked
# modifications/deletions outside Module 14, so pre-existing instructor scripts
# do not block this tightly-scoped release.
$trackedChanges = @(Invoke-Git @("diff", "--name-only"))
$outsideTrackedChanges = @($trackedChanges | Where-Object { $_ -notlike "$ModuleRelative/*" })
if ($outsideTrackedChanges.Count -gt 0) {
    Stop-Release "Tracked changes exist outside Module 14: $($outsideTrackedChanges -join ', '). No files were staged."
}

$staged = @(Invoke-Git @("diff", "--cached", "--name-only"))
if ($staged.Count -gt 0) {
    Stop-Release "There are already staged changes. Commit or unstage them deliberately before running this release."
}

$account = Invoke-AzJson @("account", "show", "--output", "json")
if ($account.id -ne $SubscriptionId -or $account.name -ne "Terraform" -or $account.state -ne "Enabled") {
    Stop-Release "Azure subscription is not the expected enabled Terraform subscription."
}

$terraformVersion = (& terraform version -json 2>$null | ConvertFrom-Json).terraform_version
if ($terraformVersion -ne "1.12.2") { Stop-Release "Terraform 1.12.2 required; found '$terraformVersion'." }

$lockPath = Join-Path $TerraformRoot ".terraform.lock.hcl"
if (-not (Test-Path $lockPath)) { Stop-Release "Module 14 provider lock file is missing." }
$lockText = Get-Content $lockPath -Raw
if ($lockText -notmatch 'provider "registry\.terraform\.io/hashicorp/azurerm"' -or $lockText -notmatch 'version\s*=\s*"4\.74\.0"') {
    Stop-Release "AzureRM provider lock does not pin 4.74.0."
}

Write-Host "PASS: Repository, branch, origin, subscription, Terraform and provider lock."

Write-Host ""
Write-Host "============================================================"
Write-Host "2. MODULE 14 EVIDENCE GATE"
Write-Host "============================================================"

$requiredScreenshots = @(
    "M14-01-terraform-plan.png",
    "M14-02-vm-network-details.png",
    "M14-03-http-application-response.png"
)
$evidenceDir = Join-Path $ModuleRoot "evidence"
foreach ($name in $requiredScreenshots) {
    $file = Join-Path $evidenceDir $name
    if (-not (Test-Path $file)) { Stop-Release "Required screenshot missing: $name" }
    if ((Get-Item $file).Length -lt 1000) { Stop-Release "Screenshot appears empty or invalid: $name" }
    Write-Host "PASS: $name"
}
$pngFiles = @(Get-ChildItem $evidenceDir -Filter "*.png" -File -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Name)
$unlisted = @($pngFiles | Where-Object { $_ -notin $requiredScreenshots })
if ($unlisted.Count -gt 0) { Stop-Release "Unlisted PNG evidence files found: $($unlisted -join ', ')" }

$screenshotChecklist = Join-Path $ModuleRoot "SCREENSHOTS.md"
$readme = Join-Path $ModuleRoot "README.md"
if (-not (Test-Path $screenshotChecklist)) { Stop-Release "SCREENSHOTS.md is missing." }
if (-not (Test-Path $readme)) { Stop-Release "README.md is missing." }
$checklistText = Get-Content $screenshotChecklist -Raw
foreach ($name in $requiredScreenshots) {
    if ($checklistText -notmatch [regex]::Escape($name)) { Stop-Release "SCREENSHOTS.md does not list $name." }
}
Write-Host "PASS: Three required screenshots and checklist."

Write-Host ""
Write-Host "============================================================"
Write-Host "3. TERRAFORM STATE AND AZURE CLEANUP VERIFICATION"
Write-Host "============================================================"

Set-Location $TerraformRoot
$stateList = & terraform state list 2>&1
$stateExit = $LASTEXITCODE
if ($stateExit -ne 0) { Stop-Release "Unable to read Terraform state: $($stateList -join ' ')" }
if (@($stateList | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count -gt 0) {
    Stop-Release "Current Module 14 Terraform state is not empty. This release script does not destroy resources."
}
Write-Host "PASS: Current Terraform state is empty; no stale resources are represented."

Assert-AzureResourceAbsent -Label "Module 14 VM $VmName" -AzArguments @("vm", "show", "--resource-group", $ResourceGroup, "--name", $VmName, "--output", "json")
Assert-AzureResourceAbsent -Label "Module 14 NIC $NicName" -AzArguments @("network", "nic", "show", "--resource-group", $ResourceGroup, "--name", $NicName, "--output", "json")

$vnet = Invoke-AzJson @("network", "vnet", "show", "--resource-group", $ResourceGroup, "--name", $VnetName, "--output", "json")
if ($vnet.location -ne "norwaywest") { Stop-Release "Shared VNet is missing or in an unexpected region." }

$appSubnet = Invoke-AzJson @("network", "vnet", "subnet", "show", "--resource-group", $ResourceGroup, "--vnet-name", $VnetName, "--name", "snet-app", "--output", "json")
$dataSubnet = Invoke-AzJson @("network", "vnet", "subnet", "show", "--resource-group", $ResourceGroup, "--vnet-name", $VnetName, "--name", "snet-data", "--output", "json")
$nsg = Invoke-AzJson @("network", "nsg", "show", "--resource-group", $ResourceGroup, "--name", $NsgName, "--output", "json")

if ($appSubnet.addressPrefix -ne "10.40.1.0/24") { Stop-Release "Shared app subnet is not as expected." }
if ($dataSubnet.addressPrefix -ne "10.40.2.0/24") { Stop-Release "Shared data subnet is not as expected." }
if (-not $appSubnet.networkSecurityGroup -or $appSubnet.networkSecurityGroup.id -notmatch "/$NsgName$") {
    Stop-Release "The app subnet is not associated with the expected shared NSG."
}

$allowRule = @($nsg.securityRules | Where-Object { $_.name -eq "Allow-App-TCP-8080" -and $_.access -eq "Allow" -and $_.destinationPortRange -eq "8080" -and $_.priority -eq 300 })
$denyRule = @($nsg.securityRules | Where-Object { $_.name -eq "Deny-SSH-From-Internet" -and $_.access -eq "Deny" -and $_.destinationPortRange -eq "22" -and $_.priority -eq 4000 })
if ($allowRule.Count -ne 1 -or $denyRule.Count -ne 1) { Stop-Release "Expected shared NSG rules were not both found." }

Write-Host "PASS: Shared VNet, both subnets, app-subnet NSG association and both NSG rules remain intact."
Write-Host "PASS: Module 14 VM and NIC are absent. No destroy action is required."

Write-Host ""
Write-Host "============================================================"
Write-Host "4. SAFE FILE SELECTION AND STAGING"
Write-Host "============================================================"

Set-Location $RepoRoot
$allowedToolFiles = @(
    "instructor-tools/Release-TF004-Day03-Module14.ps1"
)

$moduleFiles = @(Get-ChildItem $ModuleRoot -Recurse -File | Where-Object {
    $relative = $_.FullName.Substring($RepoRoot.Length + 1).Replace("\", "/")
    $name = $_.Name
    $isExcluded = $relative -match '(^|/)\.terraform(/|$)' -or
        $name -match '(^|\.)(tfstate|tfstate\.backup)$' -or
        $name -match '\.tfstate(\.backup)?$' -or
        $name -match '^terraform\.tfvars(\..*)?$' -or
        $name -match '\.tfvars(\.json)?$' -or
        $name -match '(^|/)(tfplan|.*\.tfplan)$' -or
        $name -match '\.(pem|key|pfx|p12)$' -or
        $name -match '(^|/)(id_rsa|id_ed25519)$'
    if ($isExcluded) {
        Write-Host "EXCLUDED (local/sensitive): $relative"
        return $false
    }
    $extension = $_.Extension.ToLowerInvariant()
    return $extension -in @(".md", ".tf", ".hcl", ".png", ".ps1", ".sh", ".yaml", ".yml", ".json", ".txt")
})

if ($moduleFiles.Count -eq 0) { Stop-Release "No approved Module 14 files found to stage." }

$stagePaths = @()
foreach ($file in $moduleFiles) {
    $stagePaths += $file.FullName.Substring($RepoRoot.Length + 1).Replace("\", "/")
}
foreach ($toolFile in $allowedToolFiles) {
    $full = Join-Path $RepoRoot $toolFile
    if (Test-Path $full) { $stagePaths += $toolFile }
}
$stagePaths = @($stagePaths | Sort-Object -Unique)

Invoke-Git (@("add", "--") + $stagePaths) | Out-Null

$stagedNames = @(Invoke-Git @("diff", "--cached", "--name-only"))
$forbidden = @($stagedNames | Where-Object {
    $_ -match '(^|/)\.terraform(/|$)' -or
    $_ -match '\.tfstate(\.backup)?$' -or
    $_ -match '(^|/)terraform\.tfvars(\..*)?$' -or
    $_ -match '\.tfvars(\.json)?$' -or
    $_ -match '(^|/)(tfplan|.*\.tfplan)$' -or
    $_ -match '\.(pem|key|pfx|p12)$' -or
    $_ -match '(^|/)(id_rsa|id_ed25519)$'
})
if ($forbidden.Count -gt 0) {
    & git reset --quiet
    Stop-Release "Forbidden files were staged; staging was cleared. Review: $($forbidden -join ', ')"
}

$unexpected = @($stagedNames | Where-Object {
    $_ -notlike "$ModuleRelative/*" -and $_ -notin $allowedToolFiles
})
if ($unexpected.Count -gt 0) {
    & git reset --quiet
    Stop-Release "Unexpected staged paths detected; staging was cleared: $($unexpected -join ', ')"
}

Invoke-Git @("diff", "--cached", "--check") | Out-Null
if ($stagedNames.Count -eq 0) { Stop-Release "Nothing was staged; refusing to create an empty commit." }

Write-Host "Staged files:"
foreach ($name in $stagedNames) { Write-Host "  $name" }
Write-Host "PASS: Staged paths are limited to approved Module 14 files and diagnostic/release tools."
Write-Host "PASS: No state, tfvars, plans, .terraform directories or private keys staged."

Write-Host ""
Write-Host "============================================================"
Write-Host "5. REMOTE CHECK, COMMIT AND PUSH"
Write-Host "============================================================"

Invoke-Git @("fetch", "origin", "dev") | Out-Null
$counts = (Invoke-Git @("rev-list", "--left-right", "--count", "HEAD...origin/dev") | Select-Object -First 1).Trim() -split '\s+'
$ahead = [int]$counts[0]
$behind = [int]$counts[1]
if ($behind -gt 0) {
    & git reset --quiet
    Stop-Release "Local dev is behind origin/dev. Staging cleared; integrate remote changes before release."
}

$reportLines = @(
    "PMWI Terraform Associate 004 - Module 14 Release Verification",
    "Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')",
    "Branch: dev",
    "Terraform: 1.12.2",
    "AzureRM: 4.74.0",
    "Subscription: Terraform ($SubscriptionId)",
    "Module 14 state: empty",
    "Module 14 VM: verified absent",
    "Module 14 NIC: verified absent",
    "Shared VNet: present",
    "Shared app and data subnets: present",
    "App subnet NSG association: present",
    "Expected NSG rules: present",
    "Required screenshots: 3 present; no unlisted PNGs",
    "Forbidden local/sensitive files: excluded from staging",
    "Staged paths:",
    ($stagedNames -join "`n")
)
$reportLines | Set-Content -Path $ReportPath -Encoding UTF8
Write-Host "Release report saved: $ReportPath"

# Add the release report after it has been written.
$reportRelative = $ReportPath.Substring($RepoRoot.Length + 1).Replace("\", "/")
Invoke-Git @("add", "--", $reportRelative) | Out-Null
Invoke-Git @("diff", "--cached", "--check") | Out-Null

$finalStaged = @(Invoke-Git @("diff", "--cached", "--name-only"))
$badFinal = @($finalStaged | Where-Object {
    $_ -match '\.tfstate(\.backup)?$' -or
    $_ -match '(^|/)terraform\.tfvars(\..*)?$' -or
    $_ -match '\.tfvars(\.json)?$' -or
    $_ -match '(^|/)\.terraform(/|$)' -or
    $_ -match '(^|/)(tfplan|.*\.tfplan)$' -or
    $_ -match '\.(pem|key|pfx|p12)$'
})
if ($badFinal.Count -gt 0) {
    & git reset --quiet
    Stop-Release "Final staged-file safety scan failed. Staging cleared."
}

$commitMessage = "Complete Module 14 VM networking lab and evidence"
Invoke-Git @("commit", "-m", $commitMessage) | Out-Null
Invoke-Git @("push", "origin", "dev") | Out-Null
Invoke-Git @("fetch", "origin", "dev") | Out-Null

$localHead = (Invoke-Git @("rev-parse", "HEAD") | Select-Object -First 1).Trim()
$remoteHead = (Invoke-Git @("rev-parse", "origin/dev") | Select-Object -First 1).Trim()
if ($localHead -ne $remoteHead) { Stop-Release "Push verification failed: local HEAD does not match origin/dev." }

Write-Host ""
Write-Host "============================================================"
Write-Host "DAY 03 MODULE 14 RELEASE SUCCESSFUL"
Write-Host "============================================================"
Write-Host "Commit: $localHead"
Write-Host "Branch: dev"
Write-Host "Remote: origin/dev"
Write-Host "Module 14 Azure VM and NIC are absent."
Write-Host "Shared networking resources remain intact."
Write-Host "Terraform state, tfvars, plans and private keys were not committed."
Write-Host "Release report: $ReportPath"
