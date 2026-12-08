# Module 12 – Focused Screenshot Evidence

Capture only evidence that demonstrates a distinct learning outcome. Avoid duplicate screenshots of generic command success.

| ID | Evidence | Teaching / assessment value |
|---|---|---|
| M12-01 | Student environment summary showing active subscription, student identity, assigned RG and `norwaywest` | Confirms correct student isolation and environment |
| M12-02 | Terraform configuration showing VNet CIDR and both subnet CIDRs | Demonstrates network design and address segmentation |
| M12-03 | `terraform plan` summary showing the three expected resources and correct scope | Demonstrates review of intended infrastructure before deployment |
| M12-04 | Azure Portal VNet overview with both subnets after authorised apply | Confirms practical Azure outcome |

Do not capture credentials, tokens, personal account details beyond the minimum student identifier, or sensitive portal data. Do not capture a screenshot of `terraform.tfvars` if it contains unnecessary identifying information.

Evidence is stored under this module's `evidence/` directory. Use the ID in the filename, for example `M12-03-terraform-plan.png`.
