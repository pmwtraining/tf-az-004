#!/usr/bin/env bash
cd /home/student01/clouddrive/tf-az-004

set -euo pipefail
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules/terraform

echo "WARNING: Module 14 must be fully cleaned up before destroying this module."
read -r -p "Type DESTROY-MODULE-13 to continue: " CONFIRM
[[ "$CONFIRM" == "DESTROY-MODULE-13" ]] || { echo "Cleanup cancelled."; exit 1; }
terraform destroy
