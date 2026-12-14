#!/usr/bin/env bash
# STUDENT — Module 09: Multiple VMs with Variables and for_each
# Run from Azure Cloud Shell. This script prepares and validates only.
# It does not apply or destroy infrastructure.

cd "/usr/csuser/clouddrive/tf-az-004/Day02-Variables-and-VMs/09-Multiple-VMs-with-Variables-and-for_each/terraform"
echo "Working directory: $(pwd)"
set -euo pipefail

echo "== Terraform version =="
terraform version
terraform version | grep -F "Terraform v1.12.2"

echo "== Create student variables file =="
if [[ ! -f terraform.tfvars ]]; then
  cp terraform.tfvars.example terraform.tfvars
  echo "Created terraform.tfvars. Edit it with your subscription ID, SSH public key and workstation CIDR."
else
  echo "terraform.tfvars already exists; leaving it unchanged."
fi

echo "== Initialize providers =="
terraform init

echo "== Check provider lock file =="
test -f .terraform.lock.hcl
grep -F 'hashicorp/azurerm' .terraform.lock.hcl
grep -F 'version     = "4.74.0"' .terraform.lock.hcl

echo "== Format check =="
terraform fmt -check -recursive

echo "== Validate =="
terraform validate

echo "== Provider versions =="
terraform providers

echo "== Plan =="
terraform plan

echo "No apply or destroy has been run. Review the plan with your instructor."
echo "Deployment requires explicit instructor authorization."
