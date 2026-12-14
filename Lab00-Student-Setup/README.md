# Lab 00 — Student Environment Setup

**Course:** PMWI — Terraform Associate 004  
**Duration:** 45–60 minutes  
**Difficulty:** Foundation  
**Environment:** Microsoft Azure, Azure Cloud Shell, GitHub  
**Required Terraform CLI:** `1.12.2` exactly  
**AzureRM provider baseline:** `4.74.0` (used in later Terraform configurations)

---

## 1. Lab objectives

By the end of this lab, you will be able to:

1. Access the PMWI Azure training environment.
2. Authenticate using your assigned student account and MFA.
3. Open Azure Cloud Shell and verify persistent storage.
4. Run the PMWI student startup setup script.
5. Verify Terraform CLI `1.12.2` is selected, including after a fresh Cloud Shell session.
6. Verify your Azure subscription and allocated resource group.
7. Verify Azure CLI and Git.
8. Clone the PMWI Terraform Associate 004 repository.
9. Create a persistent course working directory.

**Lab00 is an environment qualification lab. It does not deploy Azure resources.**
Terraform initialization, provider installation, configuration validation and `.terraform.lock.hcl` generation begin in the relevant later lab. Terraform state remains local until the dedicated remote-state lab.

## 2. Prerequisites and classroom values

You need your assigned student account, password, required MFA method and internet access.

| Setting | Expected value |
|---|---|
| Tenant | Instructor-provided PMWI training tenant |
| Subscription | `Terraform` (or instructor-provided subscription) |
| Student resource group | `rg-tf004-studentNN` |
| Azure region | `norwayeast` |
| Cloud Shell | Bash |
| Persistent storage | `~/clouddrive` |
| Terraform CLI | `1.12.2` |
| AzureRM provider | `4.74.0` when first required by a lab |

**Important:** The instructor must provide the current tenant, subscription and resource-group allocation. Do not hard-code another student's resource group or use another student's credentials.

## 3. Sign in and open Cloud Shell

1. Open the [Azure portal](https://portal.azure.com).
2. Sign in with your assigned student account.
3. Complete MFA if prompted.
4. Open Cloud Shell from the portal toolbar.
5. Select **Bash**.
6. Use the instructor-approved persistent storage account and file share if Cloud Shell asks you to configure storage.

Verify persistent storage:

```bash
echo "$HOME"
ls -ld "$HOME/clouddrive"
```

Expected: `~/clouddrive` exists and is accessible.

Do not store course files only in temporary directories.

## 4. Run the PMWI student startup setup script

The startup script is included in this folder:

```text
Lab00-Student-Setup/
├── README.md
└── PMWI-TF004-Student-Startup-Setup.sh
```

Upload `PMWI-TF004-Student-Startup-Setup.sh` into your Cloud Shell home directory, or copy it from the cloned course repository once the repository has been obtained.

Run:

```bash
chmod +x ~/PMWI-TF004-Student-Startup-Setup.sh
~/PMWI-TF004-Student-Startup-Setup.sh
```

The script:

- Checks that Cloud Shell is Linux AMD64 and `~/clouddrive` is mounted.
- Checks for the course Terraform binary at `~/clouddrive/bin/terraform`.
- Downloads Terraform `1.12.2` from HashiCorp if required and verifies the archive against the published SHA256 checksum list.
- Installs a managed command wrapper at `~/.local/bin/terraform`.
- Verifies that the current shell selects Terraform `1.12.2`.
- Checks Azure CLI authentication, the active subscription and the student's expected resource group where possible.
- Creates `~/clouddrive/terraform-004`.
- Saves a timestamped report under `~/clouddrive/pmwi-logs/`.

The script adds a managed PMWI Terraform PATH block to `~/.bashrc` so that `~/.local/bin` takes priority in future interactive Bash sessions. It does not modify `~/.bash_profile`, `PROMPT_COMMAND`, Docker settings or existing aliases.

The script does not change Azure permissions or subscription selection, create or delete Azure resources, run Terraform deployment commands, initialize Terraform, or configure remote state.

### Expected current-session result

```text
Selected command: /home/<student>/.local/bin/terraform
Selected version: Terraform v1.12.2
[PASS] The current shell is using Terraform 1.12.2.
```

If the script reports an Azure login, subscription or resource-group issue, stop and contact the instructor. The script deliberately does not change Azure access or switch subscriptions automatically.

## 5. Verify Terraform persistence after reopening Cloud Shell

A successful check in the current terminal does not prove that the next Cloud Shell session selects the same executable.

1. Close Cloud Shell completely.
2. Reopen Cloud Shell using Bash.
3. Run:

```bash
command -v terraform
terraform version | head -1
```

Expected:

```text
/home/<student>/.local/bin/terraform
Terraform v1.12.2
```

If the selected command or version differs:

1. Do not upgrade Terraform.
2. Run the startup setup script again.
3. If it still fails, provide the instructor with the latest report from `~/clouddrive/pmwi-logs/`.

The version notice saying a newer Terraform release is available is informational. **Do not upgrade:** the course baseline is exactly `1.12.2`.

## 6. Verify Azure CLI and subscription

Run:

```bash
az version
az account show --query "{Subscription:name, SubscriptionId:id, Tenant:tenantId, User:user.name}" --output table
```

Confirm that the active subscription is the one supplied by the instructor (normally `Terraform`).

If the instructor has asked you to select the course subscription, use the exact subscription name or ID they provided:

```bash
az account set --subscription "Terraform"
az account show --query name --output tsv
```

Do not copy access tokens or credentials into course files or chat.

## 7. Verify your allocated resource group

Replace the example with your allocated resource group:

```bash
az group show \
  --name rg-tf004-student01 \
  --query "{Name:name, Location:location, ProvisioningState:properties.provisioningState}" \
  --output table
```

Expected location: `norwayeast`.

Each student should have access to their own resource group only. Do not probe other students' resource groups unless the instructor explicitly directs a controlled permissions test.

If your resource group cannot be found or accessed, stop and ask the instructor to check the allocation and RBAC assignment.

## 8. Verify Git and clone the course repository

Check Git:

```bash
git --version
```

Clone the canonical course repository:

```bash
mkdir -p ~/clouddrive/pmwi-training
cd ~/clouddrive/pmwi-training
git clone https://github.com/pmwtraining/tf-az-004.git
cd tf-az-004
git remote -v
git branch -a
```

If the repository already exists, do not clone over it. Enter the existing directory and follow the instructor's instructions for updating it.

Canonical repository: [https://github.com/pmwtraining/tf-az-004](https://github.com/pmwtraining/tf-az-004)

Students should normally use the published course branch or release specified by the instructor. Do not commit student changes to the instructor's `dev` branch.

## 9. Create and verify the course working directory

The startup script creates this persistent directory:

```text
~/clouddrive/terraform-004
```

Verify:

```bash
cd ~/clouddrive/terraform-004
pwd
```

Expected: a path under `/home/<student>/clouddrive/`.

## 10. Student acceptance checklist

| No. | Check | Expected result | Status |
|---:|---|---|---|
| 1 | Azure Portal sign-in and MFA | Successful | ☐ |
| 2 | Cloud Shell Bash | Starts successfully | ☐ |
| 3 | Persistent storage | `~/clouddrive` accessible | ☐ |
| 4 | Startup setup script | Completes without fatal error | ☐ |
| 5 | Terraform executable | `~/.local/bin/terraform` | ☐ |
| 6 | Terraform CLI version | `1.12.2` | ☐ |
| 7 | Fresh-session test | Still selects `1.12.2` | ☐ |
| 8 | Azure CLI | Installed and authenticated | ☐ |
| 9 | Subscription | Instructor-assigned subscription | ☐ |
| 10 | Student resource group | Accessible; correct allocation | ☐ |
| 11 | Git | Installed and operational | ☐ |
| 12 | Course repository | Cloned successfully | ☐ |
| 13 | Working directory | Under persistent `clouddrive` | ☐ |

**PASS:** All mandatory checks pass, including the fresh-session Terraform version check.

**CONDITIONAL PASS:** Terraform `1.12.2` works in the current shell but the fresh-session selection has not been verified. The instructor must resolve this before the student proceeds with Terraform commands.

**FAIL:** The student cannot authenticate, access the assigned subscription/resource group, or run Terraform `1.12.2`.

## 11. Troubleshooting

| Problem | Action |
|---|---|
| `clouddrive` missing | Complete persistent Cloud Shell storage setup, then rerun the script. |
| Terraform `1.17.x` selected | Rerun the PMWI startup setup script; do not upgrade or replace the course baseline. |
| Course binary missing | Rerun the setup script with internet access so it can download and verify Terraform `1.12.2`. |
| Azure CLI is not signed in | Complete the Cloud Shell Azure sign-in flow and rerun the checks. |
| Wrong subscription | Follow the instructor's subscription selection instructions. |
| Resource group access denied | Stop and ask the instructor to verify the student allocation and RBAC. |
| Git clone fails | Check network access and the canonical repository URL. |
| Fresh-session Terraform selection fails | Give the instructor the report under `~/clouddrive/pmwi-logs/`. |

## 12. Instructor verification

Before the student progresses, confirm:

- Student is authenticated to the correct tenant.
- Student has access to the allocated resource group.
- Student has no unintended access to other student resource groups.
- Persistent Cloud Shell storage is mounted.
- Terraform CLI `1.12.2` is selected in a fresh session.
- Azure CLI authentication and subscription context are correct.
- Git repository is accessible.
- Startup report has been reviewed if any checks were conditional.

Do not grant subscription-wide administrative permissions merely to make a lab work. Resolve the specific missing role assignment at the appropriate scope.

## Completion

Lab00 is complete when the student passes the acceptance checklist and the instructor records the environment as ready.

**No Terraform configuration is initialized in Lab00. No provider lock file is generated here. No Azure resources are deployed. Terraform state remains local until the dedicated remote-state lab.**

## Next lab

**Lab01 — Terraform Configuration and Providers**

Students begin Terraform configuration, version constraints, provider requirements, initialization, validation and dependency lock files in the relevant lab.
