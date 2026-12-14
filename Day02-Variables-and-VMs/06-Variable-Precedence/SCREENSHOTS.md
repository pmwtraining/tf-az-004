# Module 06 - Screenshot Evidence

Capture genuine screenshots from the tested Azure Cloud Shell environment. Do not create, edit, or fabricate terminal output.

Keep the evidence to these three screenshots:

## 1. Bash validation

**Filename:** `module06-bash-validation.png`

Capture the Bash validation run showing:
- Terraform CLI version `1.12.2`.
- AzureRM provider version `4.74.0`.
- `terraform init`, formatting and validation checks.
- The final validation summary: `PASS=11 FAIL=0` and `MODULE 06 BASH VALIDATION PASSED`.

## 2. PowerShell validation

**Filename:** `module06-powershell-validation.png`

Capture the PowerShell validation evidence showing:
- Terraform CLI version `1.12.2`.
- AzureRM provider version `4.74.0`.
- Formatting and validation checks.
- The successful PowerShell variable-precedence test results.

## 3. Variable precedence results

**Filename:** `module06-variable-precedence-results.png`

Capture the relevant plan outputs demonstrating:
- Default and automatic variable-file precedence: `08-auto-tfvars-20`.
- Environment variable case: `08-auto-tfvars-20`.
- CLI variable files in first-then-last order: `11-cli-var-file-last`.
- CLI variable files in reverse order: `10-cli-var-file-first`.
- Explicit CLI `-var` override: `12-cli-var-last`.

## Evidence rules

- These are the maximum three screenshots for this module.
- Screenshots must show real output from the tested classroom environment.
- Bash and PowerShell evidence must both be represented.
- Do not run `terraform apply` to obtain screenshots. This module is configuration-only and must not deploy Azure resources.
- Store the PNG files in this module directory alongside this checklist.
- Before release, confirm that all three PNG files exist and are readable.
<!-- MODULE06-SUMMARY-EVIDENCE-START -->
## Required evidence

Capture **one genuine summary screenshot** for this module.

- Required filename: `module06-summary.png`
- Save it in this module's `screenshots/` directory.
- The screenshot should show the completed Bash and PowerShell validation results and the key variable-precedence outcomes.
- Use authentic terminal output; do not fabricate or alter test results.

<!-- MODULE06-SUMMARY-EVIDENCE-END -->
