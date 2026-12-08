#!/usr/bin/env bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks/terraform || exit 1
set -euo pipefail
terraform version
terraform init -input=false
terraform fmt -check
terraform validate -no-color
terraform plan -input=false -no-color
