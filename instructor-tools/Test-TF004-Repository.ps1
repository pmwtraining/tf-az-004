Set-Location (Split-Path $PSScriptRoot -Parent)
########################################################################
# PMWI TERRAFORM ASSOCIATE 004
# TEST-TF004-REPOSITORY.PS1
#
# Read-only environment and repository audit.
# Mandatory Terraform baseline: 1.12.x
########################################################################

$ErrorActionPreference = "Continue"

$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

$Root = git rev-parse --show-toplevel 2>$null

if ($LASTEXITCODE -ne 0 -or !$Root) {
    throw "Git repository not found."
}

Set-Location $Root

$EvidenceDirectory = Join-Path $Root "_evidence"

New-Item -ItemType Directory `
    -Path $EvidenceDirectory -Force | Out-Null

$ReportFile = Join-Path $EvidenceDirectory `
    "TF004-Audit-$Timestamp.txt"

$CsvFile = Join-Path $EvidenceDirectory `
    "TF004-Audit-$Timestamp.csv"

$Results = [System.Collections.Generic.List[object]]::new()
$Report = [System.Collections.Generic.List[string]]::new()

function Add-Result {
    param(
        [string]$Category,
        [string]$Check,
        [string]$Status,
        [string]$Details
    )

    $Results.Add([PSCustomObject]@{
        Category = $Category
        Check = $Check
        Status = $Status
        Details = $Details
    })

    $Colour = switch ($Status) {
        "PASS" { "Green" }
        "FAIL" { "Red" }
        "WARNING" { "Yellow" }
        default { "Cyan" }
    }

    Write-Host "[$Status] $Category : $Check" -ForegroundColor $Colour

    if ($Details) {
        Write-Host "       $Details"
    }
}

function Add-Section {
    param([string]$Title)

    $Report.Add("")
    $Report.Add("=" * 70)
    $Report.Add($Title)
    $Report.Add("=" * 70)
}

function Add-Line {
    param([string]$Text)
    $Report.Add($Text)
}

function Test-Available {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

# -------------------------------------------------------
# HEADER
# -------------------------------------------------------

$Report.Add("PMWI TERRAFORM ASSOCIATE 004")
$Report.Add("REPOSITORY AND ENVIRONMENT AUDIT")
$Report.Add("Generated: $(Get-Date)")
$Report.Add("Repository: $Root")
$Report.Add("Terraform baseline: 1.12.x")

Write-Host ""
Write-Host "============================================"
Write-Host "TERRAFORM 004 REPOSITORY AUDIT"
Write-Host "============================================"

# -------------------------------------------------------
# 1. ENVIRONMENT
# -------------------------------------------------------

Add-Section "ENVIRONMENT"

$OS = [System.Runtime.InteropServices.RuntimeInformation]::OSDescription
$PSVersion = $PSVersionTable.PSVersion.ToString()

Add-Line "Operating System: $OS"
Add-Line "PowerShell: $PSVersion"

Add-Result "Environment" "Operating System" "INFO" $OS
Add-Result "Environment" "PowerShell" "INFO" $PSVersion

if ($PSVersionTable.PSVersion.Major -ge 7) {
    Add-Result "Environment" "PowerShell 7+" "PASS" $PSVersion
}
else {
    Add-Result "Environment" "PowerShell 7+" "WARNING" $PSVersion
}

# -------------------------------------------------------
# 2. GIT
# -------------------------------------------------------

Add-Section "GIT ENVIRONMENT"

if (Test-Available "git") {

    $GitVersion = git --version
    $Branch = git branch --show-current
    $Remote = git remote get-url origin 2>$null
    $GitStatus = git status --short

    Add-Line "Git: $GitVersion"
    Add-Line "Branch: $Branch"
    Add-Line "Remote: $Remote"

    Add-Result "Git" "Installation" "PASS" $GitVersion
    Add-Result "Git" "Branch" "INFO" $Branch

    if ($Branch -eq "dev") {
        Add-Result "Git" "Development Branch" "PASS" $Branch
    }
    else {
        Add-Result "Git" "Development Branch" "WARNING" $Branch
    }

    if ($Remote -match "github\.com[:/]pmwtraining/tf-az-004") {
        Add-Result "Git" "Repository Remote" "PASS" $Remote
    }
    else {
        Add-Result "Git" "Repository Remote" "WARNING" $Remote
    }

    if ($GitStatus) {
        Add-Result "Git" "Working Tree" "WARNING" `
            "Uncommitted changes detected. Existing work preserved."

        Add-Line "UNCOMMITTED CHANGES:"

        foreach ($Item in $GitStatus) {
            Add-Line $Item
        }
    }
    else {
        Add-Result "Git" "Working Tree" "PASS" "Clean"
    }
}
else {
    Add-Result "Git" "Installation" "FAIL" "Git unavailable."
}

# -------------------------------------------------------
# 3. TERRAFORM
# -------------------------------------------------------

Add-Section "TERRAFORM VERSION"

if (Test-Available "terraform") {

    try {
        $TF = terraform version -json | ConvertFrom-Json
        $TFVersion = $TF.terraform_version

        Add-Line "Terraform: $TFVersion"

        if ($TFVersion -match '^1\.12\.') {
            Add-Result "Terraform" "Version 1.12.x" "PASS" $TFVersion
        }
        else {
            Add-Result "Terraform" "Version 1.12.x" "FAIL" `
                "Expected 1.12.x. Found $TFVersion"
        }
    }
    catch {
        Add-Result "Terraform" "Version Detection" "FAIL" `
            $_.Exception.Message
    }
}
else {
    Add-Result "Terraform" "Installation" "FAIL" "Not installed."
}

# -------------------------------------------------------
# 4. AZURE
# -------------------------------------------------------

Add-Section "AZURE ENVIRONMENT"

$AzureAuthenticated = $false

if (Test-Available "az") {

    try {
        $AzVersion = az version 2>$null | ConvertFrom-Json
        Add-Line "Azure CLI: $($AzVersion.'azure-cli')"

        Add-Result "Azure" "CLI Installation" "PASS" `
            $AzVersion.'azure-cli'

        $AccountOutput = az account show -o json 2>$null
        $AccountExitCode = $LASTEXITCODE

        if ($AccountExitCode -eq 0 -and $AccountOutput) {

            $Account = $AccountOutput | ConvertFrom-Json
            $AzureAuthenticated = $true

            Add-Line "User: $($Account.user.name)"
            Add-Line "Tenant: $($Account.tenantId)"
            Add-Line "Subscription: $($Account.name)"
            Add-Line "Subscription ID: $($Account.id)"
            Add-Line "State: $($Account.state)"

            Add-Result "Azure" "Authentication" "PASS" `
                $Account.user.name

            if ($Account.state -eq "Enabled") {
                Add-Result "Azure" "Subscription State" "PASS" `
                    $Account.state
            }
            else {
                Add-Result "Azure" "Subscription State" "FAIL" `
                    $Account.state
            }

            if ($Account.name -eq "Terraform") {
                Add-Result "Azure" "Subscription Name" "PASS" `
                    $Account.name
            }
            else {
                Add-Result "Azure" "Subscription Name" "WARNING" `
                    "Found '$($Account.name)'; documentation specifies Terraform."
            }
        }
        else {
            Add-Result "Azure" "Authentication" "FAIL" `
                "Azure CLI authentication unavailable."
        }
    }
    catch {
        Add-Result "Azure" "Verification" "FAIL" $_.Exception.Message
    }
}
else {
    Add-Result "Azure" "CLI Installation" "WARNING" "Azure CLI unavailable."
}

# -------------------------------------------------------
# 5. REPOSITORY STRUCTURE
# -------------------------------------------------------

Add-Section "REPOSITORY STRUCTURE"

$Directories = Get-ChildItem $Root -Directory |
    Where-Object {
        $_.Name -notin @(".git", ".terraform", "_evidence")
    }

foreach ($Directory in $Directories) {
    Add-Line "Directory: $($Directory.Name)"
}

Add-Result "Repository" "Root Directories" "INFO" `
    "$($Directories.Count) directories found."

# -------------------------------------------------------
# 6. TERRAFORM FILE INVENTORY
# -------------------------------------------------------

Add-Section "TERRAFORM CONFIGURATION FILES"

$TerraformFiles = @(
    Get-ChildItem $Root -Recurse -Filter "*.tf" -File |
        Where-Object {
            $_.FullName -notmatch '[\\/]\.terraform[\\/]'
        }
)

Add-Line "Terraform files: $($TerraformFiles.Count)"

foreach ($File in $TerraformFiles) {
    Add-Line $File.FullName
}

if ($TerraformFiles.Count -gt 0) {
    Add-Result "Terraform" "Configuration Inventory" "PASS" `
        "$($TerraformFiles.Count) files found."
}
else {
    Add-Result "Terraform" "Configuration Inventory" "FAIL" `
        "No Terraform files found."
}

# -------------------------------------------------------
# 7. PROVIDER LOCK FILES
# -------------------------------------------------------

Add-Section "PROVIDER LOCK FILES"

$LockFiles = @(
    Get-ChildItem $Root -Recurse `
        -Filter ".terraform.lock.hcl" -File |
        Where-Object {
            $_.FullName -notmatch '[\\/]\.terraform[\\/]'
        }
)

Add-Line "Lock files: $($LockFiles.Count)"

foreach ($File in $LockFiles) {
    Add-Line $File.FullName
}

if ($LockFiles.Count -gt 0) {
    Add-Result "Terraform" "Provider Lock Files" "PASS" `
        "$($LockFiles.Count) found."
}
else {
    Add-Result "Terraform" "Provider Lock Files" "WARNING" `
        "No provider lock files found."
}

# -------------------------------------------------------
# 8. TERRAFORM MODULE AUDIT
# -------------------------------------------------------

Add-Section "TERRAFORM MODULE AUDIT"

$TerraformDirectories = @(
    $TerraformFiles |
        Select-Object -ExpandProperty DirectoryName -Unique
)

foreach ($Directory in $TerraformDirectories) {

    $ModuleFiles = Get-ChildItem $Directory -Filter "*.tf" -File

    $HasLock = Test-Path (Join-Path $Directory ".terraform.lock.hcl")
    $HasReadme = Test-Path (Join-Path $Directory "README.md")

    Add-Line ""
    Add-Line "MODULE: $Directory"
    Add-Line "Terraform files: $($ModuleFiles.Count)"
    Add-Line "Lock file: $HasLock"
    Add-Line "README: $HasReadme"

    if ($HasLock) {
        Add-Result "Module" "Lock File" "PASS" $Directory
    }
    else {
        Add-Result "Module" "Lock File" "WARNING" `
            "Missing lock file: $Directory"
    }

    if ($HasReadme) {
        Add-Result "Module" "README" "PASS" $Directory
    }
    else {
        Add-Result "Module" "README" "WARNING" `
            "Missing README: $Directory"
    }
}

# -------------------------------------------------------
# 9. TERRAFORM VERSION CONSTRAINTS
# -------------------------------------------------------

Add-Section "VERSION AND PROVIDER CONSTRAINTS"

$VersionFiles = Get-ChildItem $Root -Recurse `
    -Include "versions.tf","terraform.tf" -File |
    Where-Object {
        $_.FullName -notmatch '[\\/]\.terraform[\\/]'
    }

foreach ($File in $VersionFiles) {

    $Content = Get-Content $File.FullName -Raw

    Add-Line ""
    Add-Line "FILE: $($File.FullName)"

    if ($Content -match 'required_version\s*=\s*"([^"]+)"') {

        $Constraint = $Matches[1]

        Add-Line "Required Terraform: $Constraint"

        Add-Result "Version Constraint" "Terraform" "INFO" `
            $Constraint
    }
    else {
        Add-Result "Version Constraint" "Terraform" "WARNING" `
            "No required_version found in $($File.Name)"
    }

    if ($Content -match 'azurerm\s*=\s*\{[\s\S]*?version\s*=\s*"([^"]+)"') {

        $ProviderVersion = $Matches[1]

        Add-Line "AzureRM: $ProviderVersion"

        Add-Result "Provider" "AzureRM Constraint" "INFO" `
            $ProviderVersion
    }
}

# -------------------------------------------------------
# 10. DOCUMENTATION
# -------------------------------------------------------

Add-Section "COURSE DOCUMENTATION"

if (Test-Path (Join-Path $Root "COURSE-STANDARDS.md")) {
    Add-Result "Documentation" "COURSE-STANDARDS.md" "PASS" "Found."
}
else {
    Add-Result "Documentation" "COURSE-STANDARDS.md" "WARNING" "Missing."
}

$Readmes = @(
    Get-ChildItem $Root -Recurse -Filter "README.md" -File |
        Where-Object {
            $_.FullName -notmatch '[\\/]\.git[\\/]|[\\/]\.terraform[\\/]'
        }
)

Add-Result "Documentation" "README Inventory" "INFO" `
    "$($Readmes.Count) README files found."

# -------------------------------------------------------
# 11. BASH AND POWERSHELL SUPPORT
# -------------------------------------------------------

Add-Section "BASH AND POWERSHELL SUPPORT"

foreach ($Directory in $TerraformDirectories) {

    $BashPath = Join-Path $Directory "bash"
    $PowerShellPath = Join-Path $Directory "powershell"

    $HasBash = Test-Path $BashPath
    $HasPowerShell = Test-Path $PowerShellPath

    Add-Line ""
    Add-Line "MODULE: $Directory"
    Add-Line "Bash directory: $HasBash"
    Add-Line "PowerShell directory: $HasPowerShell"

    if ($HasBash -and $HasPowerShell) {
        Add-Result "Shell Support" "Bash and PowerShell" "PASS" $Directory
    }
    else {
        Add-Result "Shell Support" "Bash and PowerShell" "WARNING" `
            "One or both directories missing."
    }
}

# -------------------------------------------------------
# 12. STUDENT RESOURCE GROUPS
# -------------------------------------------------------

Add-Section "AZURE STUDENT RESOURCE GROUPS"

if ($AzureAuthenticated) {

    $RGOutput = az group list `
        --query "[?starts_with(name, 'rg-tf004-student')].{Name:name,Location:location}" `
        -o json 2>$null

    $ResourceGroups = @($RGOutput | ConvertFrom-Json)

    foreach ($Group in $ResourceGroups) {
        Add-Line "$($Group.Name) : $($Group.Location)"
    }

    Add-Result "Azure" "Student Resource Groups" "INFO" `
        "$($ResourceGroups.Count) groups found."
}
else {
    Add-Result "Azure" "Student Resource Groups" "WARNING" `
        "Skipped because Azure authentication is unavailable."
}

# -------------------------------------------------------
# 13. AUDIT SUMMARY
# -------------------------------------------------------

Add-Section "AUDIT SUMMARY"

$Pass = @($Results | Where-Object Status -eq "PASS").Count
$Fail = @($Results | Where-Object Status -eq "FAIL").Count
$Warning = @($Results | Where-Object Status -eq "WARNING").Count
$Info = @($Results | Where-Object Status -eq "INFO").Count

Add-Line "PASS: $Pass"
Add-Line "FAIL: $Fail"
Add-Line "WARNING: $Warning"
Add-Line "INFO: $Info"

if ($Fail -gt 0) {
    $Overall = "FAIL - CORRECTIVE ACTION REQUIRED"
}
elseif ($Warning -gt 0) {
    $Overall = "REVIEW - WARNINGS PRESENT"
}
else {
    $Overall = "PASS"
}

Add-Line ""
Add-Line "OVERALL RESULT: $Overall"

# -------------------------------------------------------
# 14. CORRECTIVE ACTIONS
# -------------------------------------------------------

Add-Section "CORRECTIVE ACTIONS"

$Action = 0

foreach ($Result in $Results) {

    if ($Result.Status -in @("FAIL","WARNING")) {

        $Action++

        Add-Line "$Action. [$($Result.Status)] $($Result.Category)"
        Add-Line "   Check: $($Result.Check)"
        Add-Line "   Details: $($Result.Details)"
    }
}

if ($Action -eq 0) {
    Add-Line "No corrective actions identified."
}

# -------------------------------------------------------
# 15. SAVE REPORTS
# -------------------------------------------------------

$Report | Out-File -FilePath $ReportFile -Encoding utf8

$Results | Export-Csv -Path $CsvFile `
    -NoTypeInformation -Encoding utf8

# -------------------------------------------------------
# 16. FINAL OUTPUT
# -------------------------------------------------------

Write-Host ""
Write-Host "============================================"
Write-Host "TF004 REPOSITORY AUDIT COMPLETE"
Write-Host "============================================"

Write-Host "PASS:    $Pass" -ForegroundColor Green
Write-Host "FAIL:    $Fail" -ForegroundColor Red
Write-Host "WARNING: $Warning" -ForegroundColor Yellow
Write-Host "INFO:    $Info"

Write-Host ""
Write-Host "OVERALL RESULT: $Overall"

Write-Host ""
Write-Host "TEXT REPORT:"
Write-Host $ReportFile

Write-Host ""
Write-Host "CSV REPORT:"
Write-Host $CsvFile

Write-Host ""
Write-Host "============================================"

# Return failure status if mandatory checks failed.
if ($Fail -gt 0) {
    exit 2
}
