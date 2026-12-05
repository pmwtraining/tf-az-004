# Module 10 – Screenshot Evidence Record

All screenshots M10-01 through M10-08 have been captured and stored
in the screenshots directory.

Do not include passwords, tokens, private keys, or real terraform.tfvars contents.

| ID | Evidence | Expected result | Status |
|---|---|---|---|
| M10-01 | Working directory | Module 10 Terraform directory | CAPTURED |
| M10-02 | Terraform version | Terraform v1.12.2 | CAPTURED |
| M10-03 | terraform init | AzureRM 4.74.0 selected | CAPTURED |
| M10-04 | .terraform.lock.hcl | Provider selection and checksums | CAPTURED |
| M10-05 | terraform validate | Configuration valid | CAPTURED |
| M10-06 | terraform graph | DOT dependency graph generated | CAPTURED |
| M10-07 | Graph explanation | Implicit and explicit dependencies identified | CAPTURED |
| M10-08 | terraform plan | 5 to add, 0 to change, 0 to destroy | CAPTURED |
| M10-09 | Azure Portal | Conditional on authorized deployment | NOT APPLICABLE |
| M10-10 | Cleanup | Conditional on deployment and authorized cleanup | NOT APPLICABLE |

## Deployment status

No Azure infrastructure was deployed during this validation.
The Terraform plan was reviewed but not applied.

The existing student resource group was preserved.
