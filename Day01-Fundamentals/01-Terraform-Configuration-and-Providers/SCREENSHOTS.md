# Lab 01 – Screenshot Evidence

The following screenshots document the student workflow. The existing image files are retained in `images/`.

## Required screenshots

| File | Evidence to show |
|---|---|
| `03-configuration-files.png` | The supplied `versions.tf`, `provider.tf` and `main.tf` configuration. |
| `04-terraform-init.png` | Successful `terraform init -input=false -lockfile=readonly`. |
| `05-provider-version.png` | Provider selection showing AzureRM `4.74.0`. |
| `06-lock-file.png` | `.terraform.lock.hcl` showing the AzureRM provider version and checksums. |
| `07-terraform-validate.png` | Successful `terraform validate`. |
| `08-terraform-plan.png` | Plan output showing the data-source read and no managed-resource changes. |

## Capture requirements

- Capture the actual Cloud Shell output; do not fabricate or edit command results.
- Ensure the Terraform CLI version is readable in screenshot 02.
- Ensure AzureRM provider version `4.74.0` is readable in screenshots 05 and 06.
- Screenshot 08 must show that no managed Azure resources are proposed for creation, modification or destruction.
- Do not run `terraform apply` or `terraform destroy` to obtain evidence.
- Do not expose passwords, access tokens, client secrets, private keys or other credentials.
- Avoid exposing personal account information. If subscription or tenant identifiers are visible, redact them before publishing screenshots outside the classroom.
- Keep the original image filenames so the Markdown references remain valid.

## Embedded evidence



![Terraform configuration files](images/03-configuration-files.png)

![Terraform init](images/04-terraform-init.png)

![AzureRM provider version](images/05-provider-version.png)

![Provider lock file](images/06-lock-file.png)

![Terraform validate](images/07-terraform-validate.png)

![Terraform plan](images/08-terraform-plan.png)
