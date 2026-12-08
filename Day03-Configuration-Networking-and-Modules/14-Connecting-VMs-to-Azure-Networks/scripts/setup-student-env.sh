#!/usr/bin/env bash
cd /home/student01/clouddrive/tf-az-004/Day03-Configuration-Networking-and-Modules/14-Connecting-VMs-to-Azure-Networks/terraform || exit 1
set -euo pipefail

command -v az >/dev/null 2>&1 || { echo "ERROR: Azure CLI is required." >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "ERROR: Python 3 is required." >&2; exit 1; }
command -v ssh-keygen >/dev/null 2>&1 || { echo "ERROR: ssh-keygen is required." >&2; exit 1; }
az account show >/dev/null 2>&1 || { echo "ERROR: Sign in with az login first." >&2; exit 1; }

subscription_id="$(az account show --query id -o tsv)"
subscription_name="$(az account show --query name -o tsv)"
user_name="$(az account show --query user.name -o tsv)"
[[ "$subscription_name" == "Terraform" ]] || { echo "ERROR: Active subscription must be Terraform; found '$subscription_name'." >&2; exit 1; }
student_number="$(printf '%s' "$user_name" | grep -Eo 'student[0-9]{2}' | tail -n1 || true)"
[[ -n "$student_number" ]] || { echo "ERROR: Cannot derive studentNN from identity '$user_name'." >&2; exit 1; }

rg="rg-tf004-${student_number}"
vnet="vnet-tf004-${student_number}"
vm="vm-tf004-${student_number}"
nic="nic-tf004-${student_number}"
az group show --name "$rg" >/dev/null 2>&1 || { echo "ERROR: Assigned resource group '$rg' does not exist." >&2; exit 1; }
az network vnet show -g "$rg" -n "$vnet" >/dev/null 2>&1 || { echo "ERROR: Module 12 VNet '$vnet' is missing." >&2; exit 1; }
az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n snet-app >/dev/null 2>&1 || { echo "ERROR: Module 12 subnet snet-app is missing." >&2; exit 1; }
nsg_id="$(az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n snet-app --query networkSecurityGroup.id -o tsv)"
[[ -n "$nsg_id" && "$nsg_id" != "None" ]] || { echo "ERROR: snet-app has no NSG association; complete Module 13." >&2; exit 1; }

key_file="$HOME/.ssh/tf004_${student_number}"
mkdir -p "$HOME/.ssh"; chmod 700 "$HOME/.ssh"
if [[ ! -s "${key_file}.pub" ]]; then
  ssh-keygen -q -t ed25519 -N "" -C "tf004-${student_number}" -f "$key_file"
  chmod 600 "$key_file"; chmod 644 "${key_file}.pub"
fi
public_key="$(cat "${key_file}.pub")"
[[ "$public_key" == ssh-ed25519\ * ]] || { echo "ERROR: Expected an Ed25519 public key." >&2; exit 1; }

vars_file="terraform.tfvars.json"
if [[ -e "$vars_file" ]]; then
  echo "PRESERVED: $vars_file already exists; no overwrite performed."
else
  python3 - "$vars_file" "$subscription_id" "$rg" "$vnet" "$vm" "$nic" "$public_key" <<'PY'
import json, sys
path, sub, rg, vnet, vm, nic, pub = sys.argv[1:]
data = {"subscription_id": sub, "resource_group_name": rg, "location": "norwaywest",
        "vnet_name": vnet, "subnet_name": "snet-app", "vm_name": vm, "nic_name": nic,
        "vm_size": "Standard_D2s_v5", "admin_username": "azureuser",
        "admin_ssh_public_key": pub}
with open(path, "x", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
  chmod 600 "$vars_file"
  echo "CREATED: $vars_file"
fi

echo "Subscription: $subscription_name"
echo "Identity: $user_name"
echo "Resource group: $rg"
echo "VNet/subnet: $vnet / snet-app"
echo "NSG association: verified"
echo "Region: norwaywest | VM size: Standard_D2s_v5"
echo "SSH public key: ${key_file}.pub; private key remains outside the repository."
