# Module 11 — Isolated Lifecycle Demonstration

This directory is a local-only Terraform configuration for lifecycle experiments.
It uses Terraform's built-in `terraform_data` resource and has no Azure provider,
Azure resources, credentials, or remote backend.

Use Terraform CLI 1.12.2. Run `terraform init` here, then `terraform apply`
once to create local demonstration state. Change one input at a time and run
`terraform plan` to observe the replacement actions. Do not copy state from
the Azure root module. Keep this directory's local `terraform.tfstate` separate.

Bash:
```bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/11-Lifecycle-Meta-Arguments/lifecycle-demo
terraform version
terraform init
terraform apply
```

PowerShell:
```powershell
Set-Location "/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/11-Lifecycle-Meta-Arguments/lifecycle-demo"
terraform version
terraform init
terraform apply
```

For `replace_triggered_by`, change `deployment_revision` in `terraform.tfvars`
to `revision-2`, then run `terraform plan`. Restore it to `revision-1` and apply
before testing the other demonstration.

For `create_before_destroy`, change `replacement_revision` to `revision-2`,
then run `terraform plan`. The plan should show the replacement object being
created before the old object is destroyed.

All apply commands in this directory affect only local `terraform_data`
objects. Never run apply or destroy against the Azure root module as part of
the student exercise.
