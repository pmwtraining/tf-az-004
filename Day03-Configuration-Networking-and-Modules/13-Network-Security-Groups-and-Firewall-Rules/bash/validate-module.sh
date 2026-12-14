#!/usr/bin/env bash
cd /home/student01/clouddrive/tf-az-004

set -euo pipefail
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/terraform
terraform version
terraform init
terraform fmt -check
terraform validate
terraform plan
