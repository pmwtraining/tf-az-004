#!/usr/bin/env bash
cd /home/student01/clouddrive/tf-az-004

set -euo pipefail
TF_DIR="/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets/terraform"
cd "$TF_DIR"

terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan
