#!/usr/bin/env bash
# STUDENT SCRIPT — Module 10
# FIRST EXECUTABLE COMMAND: enter the canonical course repository.
cd /usr/csuser/clouddrive/tf-az-004 || exit 1

set -euo pipefail
TF_DIR="/usr/csuser/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/10-Resource-Dependencies/terraform"
echo "Working directory: $(pwd)"
[[ -d "$TF_DIR" ]] || { echo "Module 10 directory not found: $TF_DIR" >&2; exit 1; }
cd "$TF_DIR"
echo "Terraform directory: $(pwd)"
terraform version
terraform init
terraform fmt -check
terraform validate
terraform graph > /tmp/tf004-module10-dependencies.dot
echo "Graph saved to /tmp/tf004-module10-dependencies.dot"
echo "Review the graph, then run terraform plan."
echo "This script does not apply or destroy infrastructure."
