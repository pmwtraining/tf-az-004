<!-- PMWI-DAY01-STEP-IMAGES:START -->

<!-- Screenshots are placed after the instructions for their mapped lab step. -->



<!-- Screenshot placement is explicitly mapped to the numbered lab instructions. -->

# Lab02 – Azure Resource Groups (Bash)

## Purpose

Use Terraform to inspect the Azure Resource Group assigned to you. This lab uses the
`azurerm_resource_group` data source only. It does not create, modify or delete Azure
infrastructure.

## Prerequisites

- Completed Lab00 student environment setup.
- Azure Cloud Shell opened with **Bash**.
- An authenticated Azure CLI session in the classroom tenant and subscription.
- Access to your assigned student resource group.
- Terraform CLI **1.12.2**.
- AzureRM provider **4.74.0**.

## 1. Confirm the environment

From the repository root:

```bash
cd "/home/student01/clouddrive/tf-az-004"
~/clouddrive/bin/terraform version
az account show --output table
```

Confirm that the active Azure account and subscription are the ones supplied by the
instructor. Do not switch subscriptions unless instructed.

## 2. Configure your assigned resource group

```bash
cd "Day01-Fundamentals/02-Azure-Resource-Groups/terraform"
```

Create your local variables file only if it does not already exist:

```bash
if [ ! -f terraform.tfvars ]; then
  cp terraform.tfvars.example terraform.tfvars
fi
```

Edit `terraform.tfvars` and set `resource_group_name` to your assigned resource group.
For example, Student01 uses:

```hcl
resource_group_name = "rg-tf004-student01"
```

Other students must use their own resource group name (`rg-tf004-studentNN`).
The expected region defaults to `norwayeast`; the default does not need changing for
this classroom exercise.

**Do not commit `terraform.tfvars`.** It is a local student configuration file.


![bash: terraform configuration](../images/03-terraform-configuration.png)

## 3. Initialise Terraform

```bash
~/clouddrive/bin/terraform init
```

Initialisation should select AzureRM provider version **4.74.0** and use the committed
`.terraform.lock.hcl` file.

Inspect the selected provider:

```bash
~/clouddrive/bin/terraform providers
```


![bash: terraform init](../images/04-terraform-init.png)

![bash: provider version](../images/05-provider-version.png)

![bash: lock file](../images/06-lock-file.png)

## 4. Validate the configuration

```bash
~/clouddrive/bin/terraform fmt -check
~/clouddrive/bin/terraform validate
```

Expected result: the configuration is valid.


![bash: terraform validate](../images/07-terraform-validate.png)

## 5. Create and inspect a plan

```bash
~/clouddrive/bin/terraform plan
```

Review the planned outputs:

- `resource_group_name` – your assigned resource group.
- `resource_group_location` – the Azure region reported by Azure.
- `resource_group_tags` – tags associated with the resource group.
- `location_check` – `true` when the actual region matches `norwayeast`.

The plan should report **no infrastructure changes**. This lab reads an existing
resource group; it does not manage it.

Do not run `terraform apply` or `terraform destroy` for this lab.


![bash: terraform plan](../images/08-terraform-plan.png)

## 6. Compare with Azure

In the Azure portal, open **Resource groups**, select your assigned resource group,
and compare its name, location and tags with the values shown in the Terraform plan.


![bash: resource group details](../images/09-resource-group-details.png)

## Expected result

- The data source successfully reads your assigned resource group.
- The resource group location is `norwayeast`.
- `location_check` is `true` when the location matches the expected region.
- Terraform proposes no infrastructure changes.

If the lookup fails, check the spelling of `resource_group_name`, your active Azure
account and subscription, and your access to the assigned resource group.

## Cleanup

No cleanup is required. No Azure resources are created by this lab. Keep your local
`terraform.tfvars` and Terraform state files in place; do not commit them.

<!-- PMWI-DAY01-STEP-IMAGES:END -->
