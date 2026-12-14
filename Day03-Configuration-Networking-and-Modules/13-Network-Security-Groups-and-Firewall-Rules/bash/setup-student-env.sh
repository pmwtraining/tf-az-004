#!/usr/bin/env bash
cd /home/student01/clouddrive/tf-az-004

set -euo pipefail
MODULE_DIR="/home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/13-Network-Security-Groups-and-Firewall-Rules"
TF_DIR="${MODULE_DIR}/terraform"
TFVARS="${TF_DIR}/terraform.tfvars"

command -v az >/dev/null 2>&1 || { echo "ERROR: Azure CLI is not installed." >&2; exit 1; }
command -v terraform >/dev/null 2>&1 || { echo "ERROR: Terraform is not installed." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: python3 is required to parse Azure CLI JSON." >&2; exit 1; }
mkdir -p "$TF_DIR"

ACCOUNT_JSON="$(az account show --output json 2>/dev/null)" || { echo "ERROR: Azure CLI is not authenticated." >&2; exit 1; }
SUBSCRIPTION_ID="$(printf '%s' "$ACCOUNT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("id",""))')"
SUBSCRIPTION_NAME="$(printf '%s' "$ACCOUNT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("name",""))')"
USER_NAME="$(printf '%s' "$ACCOUNT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("user",{}).get("name",""))')"

[[ "$SUBSCRIPTION_NAME" == "Terraform" ]] || { echo "ERROR: Active subscription is '$SUBSCRIPTION_NAME'; expected 'Terraform'." >&2; exit 1; }
[[ "$SUBSCRIPTION_ID" =~ ^[0-9a-fA-F-]{36}$ ]] || { echo "ERROR: Invalid subscription ID." >&2; exit 1; }
STUDENT_MATCH="$(printf '%s' "$USER_NAME" | grep -Eio 'student[0-9]{2}' | head -n1 || true)"
[[ -n "$STUDENT_MATCH" ]] || { echo "ERROR: Cannot derive studentNN from '$USER_NAME'." >&2; exit 1; }

RESOURCE_GROUP="rg-tf004-${STUDENT_MATCH}"
VNET_NAME="vnet-tf004-${STUDENT_MATCH}"
az group show --name "$RESOURCE_GROUP" --subscription "$SUBSCRIPTION_ID" --output none 2>/dev/null || { echo "ERROR: Assigned resource group '$RESOURCE_GROUP' not found." >&2; exit 1; }
az network vnet show --resource-group "$RESOURCE_GROUP" --name "$VNET_NAME" --subscription "$SUBSCRIPTION_ID" --output none 2>/dev/null || { echo "ERROR: Required VNet '$VNET_NAME' not found. Apply Module 12 first." >&2; exit 1; }
az network vnet subnet show --resource-group "$RESOURCE_GROUP" --vnet-name "$VNET_NAME" --name snet-app --subscription "$SUBSCRIPTION_ID" --output none 2>/dev/null || { echo "ERROR: Required subnet 'snet-app' not found. Apply Module 12 first." >&2; exit 1; }

if [[ -e "$TFVARS" ]]; then
  echo "PRESERVED: Existing terraform.tfvars was not overwritten. Verify all values before continuing."
else
  cat > "$TFVARS" <<EOF
subscription_id      = "${SUBSCRIPTION_ID}"
resource_group_name  = "${RESOURCE_GROUP}"
location             = "norwaywest"
virtual_network_name = "${VNET_NAME}"
app_subnet_name      = "snet-app"
EOF
  chmod 600 "$TFVARS"
  echo "CREATED: $TFVARS"
fi

printf 'Subscription: %s\nIdentity: %s\nResource group: %s\nVNet: %s\nSubnet: snet-app\nRegion: norwaywest\n' "$SUBSCRIPTION_NAME" "$USER_NAME" "$RESOURCE_GROUP" "$VNET_NAME"
