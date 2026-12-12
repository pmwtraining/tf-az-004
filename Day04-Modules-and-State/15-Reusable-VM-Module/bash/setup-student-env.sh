cd /home/student01
set -euo pipefail

REPO="/home/student01/clouddrive/tf-az-004"
TFDIR="$REPO/Day04-Modules-and-State/15-Reusable-VM-Module/terraform"

command -v az >/dev/null || { echo "Azure CLI is required."; exit 1; }
command -v terraform >/dev/null || { echo "Terraform is required."; exit 1; }
az account show >/dev/null 2>&1 || { echo "Authenticate with az login first."; exit 1; }

SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
SUBSCRIPTION_NAME="$(az account show --query name -o tsv)"
USER_ID="$(az ad signed-in-user show --query userPrincipalName -o tsv)"

[[ "$SUBSCRIPTION_NAME" == "Terraform" ]] || { echo "Wrong subscription: $SUBSCRIPTION_NAME"; exit 1; }
STUDENT_NUMBER="$(echo "$USER_ID" | grep -oE 'student[0-9]+' | tail -1 || true)"
[[ -n "$STUDENT_NUMBER" ]] || { echo "Cannot derive studentNN from $USER_ID"; exit 1; }

# Set this environment variable to the delegate workstation's public IPv4 /32.
# Do not use the Cloud Shell outbound IP unless SSH will originate from Cloud Shell.
DELEGATE_IP="${TF004_DELEGATE_PUBLIC_IP:-}"
[[ "$DELEGATE_IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}/32$ ]] || {
  echo "Set TF004_DELEGATE_PUBLIC_IP to the delegate workstation public IPv4 /32."
  echo 'Example: export TF004_DELEGATE_PUBLIC_IP="203.0.113.10/32"'
  exit 1
}

RESOURCE_GROUP="rg-tf004-$STUDENT_NUMBER"
VNET_NAME="vnet-tf004-$STUDENT_NUMBER"
NSG_NAME="nsg-app-tf004-$STUDENT_NUMBER"
az group show --name "$RESOURCE_GROUP" >/dev/null || { echo "Missing resource group: $RESOURCE_GROUP"; exit 1; }
az network nsg show --resource-group "$RESOURCE_GROUP" --name "$NSG_NAME" >/dev/null || {
  echo "Module 13 NSG not found: $NSG_NAME"
  exit 1
}

SSH_KEY="$HOME/.ssh/tf004_${STUDENT_NUMBER}"
if [[ ! -f "$SSH_KEY.pub" ]]; then
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -N "" -f "$SSH_KEY"
fi

TFVARS="$TFDIR/terraform.tfvars"
[[ ! -e "$TFVARS" ]] || { echo "Existing terraform.tfvars preserved; inspect it manually."; exit 1; }

SSH_PUBLIC_KEY="$(cat "$SSH_KEY.pub")"
cat > "$TFVARS" <<VARS
subscription_id = "$SUBSCRIPTION_ID"
resource_group_name = "$RESOURCE_GROUP"
location = "norwaywest"
vnet_name = "$VNET_NAME"
subnet_name = "snet-app"
network_security_group_name = "$NSG_NAME"
delegate_source_ip = "$DELEGATE_IP"
vm_name = "vm-tf004-module15"
vm_size = "Standard_D2s_v5"
admin_username = "azureuser"
ssh_public_key = "$SSH_PUBLIC_KEY"
VARS
chmod 600 "$TFVARS"

echo "Created $TFVARS for $STUDENT_NUMBER."
echo "SSH allowed only from $DELEGATE_IP."
echo "Private SSH key remains outside the repository."