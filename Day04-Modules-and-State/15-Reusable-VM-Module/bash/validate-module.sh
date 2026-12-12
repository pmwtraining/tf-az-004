cd /home/student01
set -euo pipefail
TFDIR="/home/student01/clouddrive/tf-az-004/Day04-Modules-and-State/15-Reusable-VM-Module/terraform"
cd "$TFDIR"
terraform version
terraform fmt -recursive
terraform init -input=false
terraform validate -no-color
terraform plan -input=false -no-color