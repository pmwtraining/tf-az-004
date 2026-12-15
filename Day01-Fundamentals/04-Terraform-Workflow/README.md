# Lab 04 — Terraform Workflow

> # CRITICAL RESOURCE PROTECTION — READ BEFORE STARTING
>
> **DO NOT DELETE, REPLACE, RECREATE OR UNLOCK THE LAB04 STORAGE ACCOUNT.**
>
> The Lab04 Storage Account contains the cloned course repository. It is a protected course resource and must remain in place after this lab.
>
> - Terraform address: **`azurerm_storage_account.lab04`**
> - Azure resource type: **`Microsoft.Storage/storageAccounts`**
> - Azure Storage Account name: the exact value returned by **`terraform output -raw storage_account_name`**
> - Resource group: **`rg-tf004-studentNN`** (your allocated student resource group)
> - Resource-group protection lock: **`PMWI-Protect-ResourceGroup`**
> - Storage-account protection lock: **`PMWI-Protect-StorageAccount`**
>
> **There is no destroy or cleanup-of-the-Storage-Account exercise in Lab04.** Do not remove either protection lock. Do not approve any plan that proposes to delete or replace `azurerm_storage_account.lab04`.

**Course:** PMWI Terraform Associate 004 — Azure
**Terraform CLI:** `1.12.2`
**AzureRM provider:** `4.74.0`
**Azure region:** `norwayeast`
**State:** Local

## Purpose

This lab teaches the repeatable Terraform workflow by creating, inspecting and changing one Azure Storage Account in the delegate's assigned resource group. The Storage Account is retained at the end because it contains the cloned course repository.

The lab is organised into six stages. Complete them in order and stop at each checkpoint if the expected result is not achieved.

## Learning outcomes

By the end of the lab, you can:

- verify the Azure and Terraform working environment;
- explain the purpose of the Terraform configuration and provider lock file;
- initialise, format and validate a Terraform working directory;
- generate and inspect a saved execution plan;
- apply an approved plan and inspect Terraform state;
- change Storage Account replication from LRS to GRS and restore LRS;
- perform a final, read-only review proving that the protected Storage Account remains present.

## Before you start

You need:

- access to Azure Cloud Shell;
- your assigned work/school Azure account;
- the `Terraform` training subscription;
- your assigned resource group, `rg-tf004-studentNN`;
- completion of Labs 01–03.

### Course standards

| Setting | Required value |
|---|---|
| Terraform CLI | `1.12.2` |
| Terraform constraint | `= 1.12.2` |
| AzureRM provider | `4.74.0` |
| Provider source | `hashicorp/azurerm` |
| Region | `norwayeast` |
| State | Local |
| Resource group | Existing assigned student resource group |

Do not run `terraform init -upgrade`. Keep `.terraform.lock.hcl` with the course configuration. Do not commit `terraform.tfvars`, state files, saved plans, credentials or secrets.

## Resource names — use these exact identifiers

| What | Exact name / identifier |
|---|---|
| Terraform-managed resource address | `azurerm_storage_account.lab04` |
| Azure resource type | `Microsoft.Storage/storageAccounts` |
| Physical Storage Account name | Read from `terraform output -raw storage_account_name`; do not guess or rename it |
| Student resource group | `rg-tf004-studentNN` |
| Resource-group lock | `PMWI-Protect-ResourceGroup` |
| Storage-account lock | `PMWI-Protect-StorageAccount` |

The Terraform address and the Azure Storage Account name are not the same thing. Use the Terraform address for Terraform state commands. Use the output value for Azure CLI commands.

## The six-stage workflow

| Stage | Activity | Main commands | Checkpoint |
|---|---|---|---|
| 1 | Prepare the environment | `az account show`, `az group show`, `terraform version` | Correct account, subscription, RG and CLI |
| 2 | Understand the configuration | Inspect `.tf` files and `terraform.tfvars` | Identify the protected resource |
| 3 | Initialise and validate | `terraform init`, `fmt`, `validate` | Provider installed; configuration valid |
| 4 | Plan and deploy | `terraform plan`, `show`, `apply` | Only the intended Storage Account created |
| 5 | Change and inspect | `terraform state`, `output`, replication update | LRS → GRS → LRS verified |
| 6 | Final protection check | `terraform plan`, `state`, Azure CLI, lock list | Storage Account and both locks remain |

Choose exactly one shell guide:

- [Bash instructions](bash/README.md)
- [PowerShell instructions](powershell/README.md)

## Stage 1 — Prepare the environment

Confirm your identity, subscription, resource group and Terraform version. The resource group must already exist. If any check identifies the wrong student or subscription, stop and contact the instructor.

**Checkpoint:** the signed-in identity and resource group must correspond to the same student.

## Stage 2 — Understand the configuration

Open the `terraform/` directory and inspect:

- `versions.tf` — Terraform and provider version constraints;
- `provider.tf` — AzureRM provider configuration;
- `variables.tf` — configurable inputs and validation;
- `main.tf` — data source for the existing student resource group and the Storage Account resource;
- `outputs.tf` — values returned after deployment;
- `terraform.tfvars.example` — example input values;
- `.terraform.lock.hcl` — selected provider version and checksums.

The resource group is looked up; it is not created by this lab. The Storage Account is the resource Terraform manages.

**Checkpoint:** identify `azurerm_storage_account.lab04`. This is the protected Lab04 resource. Do not rename it, replace it or delete it.

## Stage 3 — Initialise and validate

Run `terraform init`, `terraform fmt -check` and `terraform validate`. Resolve errors before planning. Inspect `terraform providers` and confirm AzureRM `4.74.0`.

**Checkpoint:** initialisation and validation complete without errors; the lock file remains unchanged.

## Stage 4 — Plan and deploy

Create a saved plan, inspect it, and check all proposed actions before applying. The initial plan should create one Storage Account and must not create or delete a resource group.

Use the exact saved plan you reviewed when applying. Do not make configuration changes between reviewing and applying it.

**Checkpoint:** one intended Storage Account exists in your own resource group. Record its physical Azure name using `terraform output -raw storage_account_name`.

## Stage 5 — Change and inspect

Inspect the Terraform state and outputs. Change `account_replication_type` from `LRS` to `GRS`, generate a new saved plan, inspect it, then apply that plan. Verify the resulting setting in Azure. Restore the configuration to `LRS`, plan and apply the reverse change, and verify again.

The replication change must be an in-place update. If Terraform proposes to destroy and recreate, replace, or delete **`azurerm_storage_account.lab04`**, stop and ask the instructor to review the plan. Do not apply it.

**Checkpoint:** Azure and Terraform both report `LRS` after the restoration step.

## Stage 6 — Final protection check (READ-ONLY)

This stage replaces the former destroy exercise. **Nothing is deleted in Stage 6.** The Lab04 Storage Account remains in Azure, together with the cloned course repository.

1. Confirm Terraform still tracks `azurerm_storage_account.lab04`.
2. Confirm Azure still contains the physical Storage Account name returned by `terraform output -raw storage_account_name`.
3. Confirm the Storage Account replication setting is `LRS`.
4. Confirm the student resource group still exists.
5. Confirm the protection locks `PMWI-Protect-ResourceGroup` and `PMWI-Protect-StorageAccount` remain in place, where assigned.
6. Run and inspect a final Terraform plan. It should report no changes when the configuration and deployed resource are in sync.

**Checkpoint:** the Storage Account is present, its repository contents have not been intentionally altered, Terraform state still tracks it, and protection locks remain. Tell the instructor if any check fails.

## Safety and cost controls

- Work only in your assigned resource group.
- Review every plan before applying it.
- **Never delete, replace, rename or recreate `azurerm_storage_account.lab04`.**
- **Never remove `PMWI-Protect-ResourceGroup` or `PMWI-Protect-StorageAccount`.**
- **Do not run `terraform destroy`, `terraform plan -destroy`, or any equivalent deletion workflow in this lab.**
- Do not use `terraform apply -auto-approve`.
- Do not run `terraform init -upgrade`.
- Do not share or commit state, saved plans, credentials or secrets.
- The final stage is read-only verification, not resource cleanup.

## Completion criteria

- [ ] Correct student identity, subscription and resource group verified.
- [ ] Terraform CLI `1.12.2` verified.
- [ ] Configuration and provider lock file inspected.
- [ ] `terraform init`, `fmt -check` and `validate` successful.
- [ ] Initial plan reviewed and approved.
- [ ] Storage Account deployed and verified.
- [ ] Physical Storage Account name recorded from Terraform output.
- [ ] Terraform state and outputs inspected.
- [ ] LRS → GRS change reviewed, applied and verified.
- [ ] GRS → LRS restoration reviewed, applied and verified.
- [ ] Final plan reviewed; no unintended changes.
- [ ] `azurerm_storage_account.lab04` remains in Terraform state.
- [ ] Azure Storage Account remains present in the assigned resource group.
- [ ] `PMWI-Protect-ResourceGroup` remains in place.
- [ ] `PMWI-Protect-StorageAccount` remains in place, where assigned.
- [ ] No deletion, replacement or unlock operation performed.

## Troubleshooting

| Symptom | Action |
|---|---|
| Wrong subscription or identity | Stop; sign in with the assigned work/school account and select `Terraform`. |
| Resource group not found | Stop; ask the instructor to verify student allocation. |
| Provider version mismatch | Check `versions.tf` and `.terraform.lock.hcl`; do not run `init -upgrade`. |
| Storage Account name unavailable | Use the course's existing name-generation/preflight procedure; do not invent a non-compliant name. |
| Plan includes resource-group creation/deletion | Stop; inspect the configuration and ask the instructor. |
| Plan proposes Storage Account replacement or deletion | **STOP. Do not apply.** The account contains the cloned repository. Ask the instructor. |
| Either protection lock is missing | Stop and notify the instructor; do not create, remove or change locks unless specifically authorised as instructor. |
| State and Azure differ | Stop; do not delete state or run `state rm`; ask the instructor. |

## Evidence

Use `SCREENSHOTS.md` for the required evidence list. Capture genuine output from your own environment. Redact tokens, credentials and sensitive values.
