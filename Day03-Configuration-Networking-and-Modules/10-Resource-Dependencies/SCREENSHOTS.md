# Module 10 – Screenshot Evidence Checklist

Do not include passwords, tokens, private keys, or real `terraform.tfvars` contents.

| ID | Evidence | Expected result |
|---|---|---|
| M10-01 | Working directory | Module 10 Terraform directory |
| M10-02 | Terraform version | Terraform v1.12.2 |
| M10-03 | `terraform init` | AzureRM 4.74.0 selected |
| M10-04 | `.terraform.lock.hcl` | Provider selection and checksums |
| M10-05 | `terraform validate` | Configuration valid |
| M10-06 | `terraform graph` | DOT dependency graph generated |
| M10-07 | Graph explanation | Implicit and explicit edges identified |
| M10-08 | `terraform plan` | Expected Module 10 network resources proposed |
| M10-09 | Azure Portal (authorized apply only) | Module 10 resources visible |
| M10-10 | Cleanup (if deployed) | Module 10 resources removed; student RG preserved |
