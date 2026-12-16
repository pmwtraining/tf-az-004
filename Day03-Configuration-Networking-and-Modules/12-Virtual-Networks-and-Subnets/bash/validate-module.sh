#!/usr/bin/env bash
cd "$(dirname "${BASH_SOURCE[0]}")/../../.."

set -euo pipefail

TF_DIR="${PWD}/Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/terraform"

if [[ ! -d "$TF_DIR" ]]; then
  echo "ERROR: Terraform directory not found: $TF_DIR" >&2
  exit 1
fi

cd "$TF_DIR"

echo "=== MODULE 12 VALIDATION ==="

terraform version
terraform init -lockfile=readonly
terraform fmt -check
terraform validate
terraform plan

echo "Module 12 validation completed. No apply or destroy was run."
