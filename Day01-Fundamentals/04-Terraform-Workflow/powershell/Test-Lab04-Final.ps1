param()
Set-Location (Join-Path $PSScriptRoot "../../..")

$ErrorActionPreference = "Continue"
$Failures = 0
$Passed = 0

$ModuleRoot = Join-Path $PSScriptRoot ".."
$ModuleRoot = [System.IO.Path]::GetFullPath($ModuleRoot)
$RepoRoot = Split-Path $ModuleRoot -Parent
$TerraformDir = Join-Path $ModuleRoot "terraform"
$PowerShellDir = Join-Path $ModuleRoot "powershell"
$ImagesDir = Join-Path $ModuleRoot "images"

function Pass($Message) {
    $script:Passed++
    Write-Host "[PASS] $Message" -ForegroundColor Green
}

function Fail($Message) {
    $script:Failures++
    Write-Host "[FAIL] $Message" -ForegroundColor Red
}

function CheckFile($Path) {
    if (Test-Path $Path -PathType Leaf) {
        Pass "File exists: $Path"
    } else {
        Fail "Missing file: $Path"
    }
}

Write-Host "`n========================================"
Write-Host " MODULE04 FINAL VALIDATION"
Write-Host "========================================`n"

Set-Location $RepoRoot

# 1. Repository and branch
$Branch = git branch --show-current
if ($Branch -eq "dev") {
    Pass "Git branch is dev"
} else {
    Fail "Expected branch dev; found $Branch"
}

# 2. Required documentation and configuration
$RequiredFiles = @(
    "$ModuleRoot/README.md",
    "$ModuleRoot/SCREENSHOTS.md",
    "$ModuleRoot/bash/README.md",
    "$PowerShellDir/README.md",
    "$TerraformDir/main.tf",
    "$TerraformDir/variables.tf",
    "$TerraformDir/provider.tf",
    "$TerraformDir/outputs.tf",
    "$TerraformDir/versions.tf",
    "$TerraformDir/terraform.tfvars.example",
    "$TerraformDir/.terraform.lock.hcl"
)

foreach ($File in $RequiredFiles) {
    CheckFile $File
}

# 3. Terraform version constraints
$VersionsFile = Join-Path $TerraformDir "versions.tf"
if (Test-Path $VersionsFile) {
    $Versions = Get-Content $VersionsFile -Raw

    if ($Versions -match 'required_version\s*=\s*"= 1\.12\.2"') {
        Pass "Terraform CLI constraint is exactly 1.12.2"
    } else {
        Fail "Terraform CLI constraint is incorrect"
    }

    if ($Versions -match 'version\s*=\s*"= 4\.74\.0"') {
        Pass "AzureRM provider constraint is exactly 4.74.0"
    } else {
        Fail "AzureRM provider constraint is incorrect"
    }

    if ($Versions -match 'source\s*=\s*"hashicorp/azurerm"') {
        Pass "AzureRM provider source is correct"
    } else {
        Fail "AzureRM provider source is incorrect"
    }
}

# 4. Provider lock file
$LockFile = Join-Path $TerraformDir ".terraform.lock.hcl"
if (Test-Path $LockFile) {
    $Lock = Get-Content $LockFile -Raw
    if ($Lock -match 'version\s*=\s*"4\.74\.0"') {
        Pass "Lock file selects AzureRM 4.74.0"
    } else {
        Fail "Lock file does not select AzureRM 4.74.0"
    }
}

# 5. Local state and backend
$TerraformFiles = Get-ChildItem $TerraformDir -Filter "*.tf" -File
$BackendMatches = $TerraformFiles | Select-String -Pattern 'backend\s+"'

if ($BackendMatches) {
    Fail "Backend configuration found; Module04 must use local state"
} else {
    Pass "No remote backend configured"
}

# 6. PowerShell script syntax
$Scripts = Get-ChildItem $PowerShellDir -Filter "*.ps1" -File

foreach ($Script in $Scripts) {
    $ParseErrors = $null
    $Tokens = $null

    [System.Management.Automation.Language.Parser]::ParseFile(
        $Script.FullName,
        [ref]$Tokens,
        [ref]$ParseErrors
    ) | Out-Null

    if ($ParseErrors.Count -eq 0) {
        Pass "PowerShell syntax: $($Script.Name)"
    } else {
        Fail "PowerShell syntax errors: $($Script.Name)"
        $ParseErrors | ForEach-Object {
            Write-Host $_.Message -ForegroundColor Red
        }
    }
}

# 7. Required new Lab04 screenshots
$ExpectedImages = @(
    "bash-04-plan-apply.png",
    "bash-05-azure-verification.png",
    "bash-06-cleanup.png",
    "powershell-04-plan-apply.png",
    "powershell-05-azure-verification.png",
    "powershell-06-cleanup.png"
)

foreach ($Image in $ExpectedImages) {
    CheckFile (Join-Path $ImagesDir $Image)
}

$ImageCount = (Get-ChildItem $ImagesDir -Filter "*.png" -File).Count

if ($ImageCount -eq 23) {
    Pass "23 screenshots present"
} else {
    Fail "Expected 23 screenshots; found $ImageCount"
}

# 8. Check student-specific and temporary files are not tracked by Git
$TrackedTerraformFiles = @(git -C $RepoRoot ls-files -- "Day01-Fundamentals/04-Terraform-Workflow/terraform")

$TrackedForbidden = $TrackedTerraformFiles | Where-Object {
    [System.IO.Path]::GetFileName($_) -match '^(terraform\.tfvars|terraform\.tfstate(\.backup)?|.*\.tfplan)$'
}

if ($TrackedForbidden) {
    $TrackedForbidden | ForEach-Object {
        Fail "Sensitive Terraform file is tracked by Git: $_"
    }
} else {
    Pass "No student tfvars, state or saved plan files are tracked by Git"
    Pass "Local Terraform working files have been preserved"
}
# 9. Check Git whitespace
git diff --check
if ($LASTEXITCODE -eq 0) {
    Pass "Git working-tree whitespace check"
} else {
    Fail "Git working-tree whitespace errors"
}

git diff --cached --check
if ($LASTEXITCODE -eq 0) {
    Pass "Git staged whitespace check"
} else {
    Fail "Git staged whitespace errors"
}

# 10. Terraform validation
Push-Location $TerraformDir

try {
    $TerraformVersion = terraform version -json | ConvertFrom-Json

    if ($TerraformVersion.terraform_version -eq "1.12.2") {
        Pass "Installed Terraform version is 1.12.2"
    } else {
        Fail "Expected Terraform 1.12.2; found $($TerraformVersion.terraform_version)"
    }

    terraform fmt -check
    if ($LASTEXITCODE -eq 0) {
        Pass "Terraform formatting"
    } else {
        Fail "Terraform formatting check"
    }

    terraform init -lockfile=readonly
    if ($LASTEXITCODE -eq 0) {
        Pass "Terraform initialization with read-only lock file"
    } else {
        Fail "Terraform initialization"
    }

    if ($LASTEXITCODE -eq 0) {
        terraform validate
        if ($LASTEXITCODE -eq 0) {
            Pass "Terraform configuration validation"
        } else {
            Fail "Terraform configuration validation"
        }
    }
}
catch {
    Fail "Terraform validation could not complete: $_"
}
finally {
    Pop-Location
}

# 11. Final report
Write-Host "`n========================================"
Write-Host " FINAL VALIDATION RESULTS"
Write-Host "========================================"
Write-Host "Passed: $Passed" -ForegroundColor Green
Write-Host "Failed: $Failures" -ForegroundColor Red

if ($Failures -eq 0) {
    Write-Host "`nMODULE04 FINAL CHECKS PASSED" -ForegroundColor Green
} else {
    Write-Host "`nMODULE04 REQUIRES CORRECTIONS" -ForegroundColor Red
}

Write-Host "`nNo Azure resources were deployed or destroyed."
Write-Host "No Git files were staged, committed or pushed."
Write-Host "========================================`n"

Set-Location $RepoRoot

if ($Failures -gt 0) {
    exit 1
}
