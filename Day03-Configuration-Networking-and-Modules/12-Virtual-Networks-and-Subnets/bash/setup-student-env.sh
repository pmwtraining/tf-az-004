#!/usr/bin/env bash
cd "$(dirname "${BASH_SOURCE[0]}")/../../.."

set -euo pipefail

MODULE_DIR="${PWD}/Day03-Configuration-Networking-and-Modules/12-Virtual-Networks-and-Subnets"
TF_DIR="${MODULE_DIR}/terraform"
TFVARS="${TF_DIR}/terraform.tfvars"

echo "PMWI TF004 - MODULE 12 STUDENT ENVIRONMENT SETUP"

command -v az >/dev/null 2>&1 || { echo "ERROR: Azure CLI is not installed." >&2; exit 1; }
command -v terraform >/dev/null 2>&1 || { echo "ERROR: Terraform is not installed." >&2; exit 1; }

[[ -d "$TF_DIR" ]] || { echo "ERROR: Terraform directory not found: $TF_DIR" >&2; exit 1; }

ACCOUNT_JSON="$(az account show --output json 2>/dev/null)" || {
  echo "ERROR: Azure CLI is not authenticated." >&2
  exit 1
}

SUBSCRIPTION_ID="$(printf '%s' "$ACCOUNT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("id",""))')"
SUBSCRIPTION_NAME="$(printf '%s' "$ACCOUNT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("name",""))')"
USER_NAME="$(printf '%s' "$ACCOUNT_JSON" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("user",{}).get("name",""))')"

[[ "$SUBSCRIPTION_NAME" == "Terraform" ]] || {
  echo "ERROR: Active subscription is '${SUBSCRIPTION_NAME}', expected 'Terraform'." >&2
  exit 1
}

[[ "$SUBSCRIPTION_ID" =~ ^[0-9a-fA-F-]{36}$ ]] || {
  echo "ERROR: Invalid subscription ID." >&2
  exit 1
}

STUDENT_MATCH="$(printf '%s' "$USER_NAME" | grep -Eio 'student[0-9]{2}' | head -n1 || true)"

[[ -n "$STUDENT_MATCH" ]] || {
  echo "ERROR: Could not derive studentNN from Azure CLI identity. No files changed." >&2
  exit 1
}

RESOURCE_GROUP="rg-tf004-${STUDENT_MATCH}"

az group show --name "$RESOURCE_GROUP" --subscription "$SUBSCRIPTION_ID" --output none || {
  echo "ERROR: Expected resource group '$RESOURCE_GROUP' was not found." >&2
  exit 1
}

if [[ -e "$TFVARS" ]]; then
  echo "PRESERVED: Existing terraform.tfvars was not overwritten."
else
  cat > "$TFVARS" <<EOF
subscription_id     = "${SUBSCRIPTION_ID}"
resource_group_name = "${RESOURCE_GROUP}"
location            = "norwaywest"
EOF
  chmod 600 "$TFVARS"
  echo "CREATED: $TFVARS"
fi

printf '\nSubscription:     %s\n' "$SUBSCRIPTION_NAME"
printf 'Student identity: %s\n' "$USER_NAME"
printf 'Resource group:   %s\n' "$RESOURCE_GROUP"
printf 'Region:           norwaywest\n'
printf '\nNo credentials or secrets were written.\n'
