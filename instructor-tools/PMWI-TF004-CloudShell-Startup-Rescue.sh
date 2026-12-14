#!/usr/bin/env bash
#
# PMWI Terraform Associate 004 - Cloud Shell Startup Rescue
# Instructor-maintained; safe for students to execute.
#
# Purpose:
#   Ensure "terraform" resolves to the course-pinned Terraform CLI 1.12.2
#   in Azure Cloud Shell, including after a fresh Cloud Shell session.
#
# Design:
#   - Uses persistent Azure Files storage: ~/clouddrive/bin/terraform
#   - Installs a small command wrapper in ~/.local/bin/terraform
#   - Azure Cloud Shell commonly places ~/.local/bin before /usr/local/bin.
#   - In repair mode, adds a managed PMWI Terraform PATH block to ~/.bashrc.
#   - Does NOT modify .bash_profile, PROMPT_COMMAND, Docker settings or aliases.
#   - Does NOT change Azure RBAC, resource groups or subscriptions.
#   - Does NOT modify Terraform state or configure a remote backend.
#   - Does NOT run terraform init/plan/apply or create Azure resources.
#   - --check-only verifies the setup without persistent file changes.
#
# Usage:
#   bash PMWI-TF004-CloudShell-Startup-Rescue.sh
#   bash PMWI-TF004-CloudShell-Startup-Rescue.sh --check-only
#   bash PMWI-TF004-CloudShell-Startup-Rescue.sh --help
#
set -Eeuo pipefail

readonly REQUIRED_VERSION="1.12.2"
readonly RELEASE_BASE="https://releases.hashicorp.com/terraform/${REQUIRED_VERSION}"
readonly COURSE_BIN_DIR="${HOME}/clouddrive/bin"
readonly COURSE_TERRAFORM="${COURSE_BIN_DIR}/terraform"
readonly USER_BIN_DIR="${HOME}/.local/bin"
readonly TERRAFORM_WRAPPER="${USER_BIN_DIR}/terraform"
readonly DOWNLOAD_DIR="${HOME}/clouddrive/downloads"
readonly LOG_DIR="${HOME}/clouddrive/pmwi-logs"

CHECK_ONLY=0
case "${1:-}" in
  "") ;;
  --check-only) CHECK_ONLY=1 ;;
  --help|-h)
    sed -n '2,35p' "$0"
    exit 0
    ;;
  *)
    echo "Unknown option: $1" >&2
    echo "Use --help for usage." >&2
    exit 2
    ;;
esac

timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$LOG_DIR"
REPORT="${LOG_DIR}/startup-rescue-${USER:-student}-${timestamp}.txt"

# Record all output in the report while retaining terminal output.
exec > >(tee -a "$REPORT") 2>&1

pass() { printf '[PASS] %s\n' "$*"; }
warn() { printf '[WARN] %s\n' "$*"; }
fail() { printf '[FAIL] %s\n' "$*"; }
section() { printf '\n========== %s ==========\n' "$*"; }

fatal() {
  fail "$*"
  echo
  echo "Rescue stopped. Report: $REPORT"
  exit 1
}

section "PMWI TF004 CLOUD SHELL STARTUP RESCUE"
echo "UTC time:       $timestamp"
echo "Linux user:     ${USER:-unknown}"
echo "Home:           $HOME"
echo "Required CLI:   Terraform v${REQUIRED_VERSION}"
echo "Mode:           $([[ $CHECK_ONLY -eq 1 ]] && echo CHECK ONLY || echo REPAIR)"
echo "Report:         $REPORT"

section "1. CLOUD SHELL AND PERSISTENT STORAGE"

[[ -n "${HOME:-}" && -d "$HOME" ]] || fatal "HOME directory is unavailable."

if [[ -d "$HOME/clouddrive" && -w "$HOME/clouddrive" ]]; then
  pass "Persistent clouddrive is mounted and writable."
else
  fatal "Persistent ~/clouddrive is missing or not writable. Configure Azure Cloud Shell persistent storage first."
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  fatal "This rescue script is for Azure Cloud Shell Linux (Bash)."
fi

arch="$(uname -m)"
case "$arch" in
  x86_64|amd64) pass "Supported architecture: $arch" ;;
  *)
    fatal "Unsupported architecture '$arch'. This course package currently expects Linux AMD64."
    ;;
esac

section "2. TERRAFORM COURSE BINARY"

binary_ok=0
if [[ -x "$COURSE_TERRAFORM" ]]; then
  direct_version="$("$COURSE_TERRAFORM" version 2>/dev/null | head -n 1 || true)"
  if [[ "$direct_version" == "Terraform v${REQUIRED_VERSION}" ]]; then
    pass "Course binary exists and reports $direct_version."
    binary_ok=1
  else
    warn "Course binary exists but reports '${direct_version:-no version output}'."
  fi
else
  warn "Course binary is missing or not executable: $COURSE_TERRAFORM"
fi

if [[ "$binary_ok" -eq 0 ]]; then
  [[ "$CHECK_ONLY" -eq 0 ]] || fatal "Check-only mode: Terraform ${REQUIRED_VERSION} is not installed correctly."

  command -v curl >/dev/null 2>&1 || fatal "curl is required to download Terraform."
  command -v unzip >/dev/null 2>&1 || fatal "unzip is required to extract Terraform."
  command -v sha256sum >/dev/null 2>&1 || fatal "sha256sum is required to verify the download."

  mkdir -p "$COURSE_BIN_DIR" "$DOWNLOAD_DIR"
  zipfile="${DOWNLOAD_DIR}/terraform_${REQUIRED_VERSION}_linux_amd64.zip"
  sumsfile="${DOWNLOAD_DIR}/terraform_${REQUIRED_VERSION}_SHA256SUMS"

  echo "Downloading official HashiCorp Terraform ${REQUIRED_VERSION} release..."
  curl --fail --location --silent --show-error \
    "${RELEASE_BASE}/terraform_${REQUIRED_VERSION}_linux_amd64.zip" \
    --output "$zipfile"
  curl --fail --location --silent --show-error \
    "${RELEASE_BASE}/terraform_${REQUIRED_VERSION}_SHA256SUMS" \
    --output "$sumsfile"

  (
    cd "$DOWNLOAD_DIR"
    grep "terraform_${REQUIRED_VERSION}_linux_amd64.zip$" "$(basename "$sumsfile")" |
      sha256sum --check -
  ) || fatal "Terraform archive checksum verification failed."

  unzip -o "$zipfile" -d "$COURSE_BIN_DIR" >/dev/null
  chmod 755 "$COURSE_TERRAFORM"

  direct_version="$("$COURSE_TERRAFORM" version 2>/dev/null | head -n 1 || true)"
  [[ "$direct_version" == "Terraform v${REQUIRED_VERSION}" ]] ||
    fatal "Downloaded binary did not report the required version."

  pass "Terraform ${REQUIRED_VERSION} installed and checksum-verified."
fi

section "3. CREATE THE SAFE COMMAND WRAPPER"

if [[ "$CHECK_ONLY" -eq 0 ]]; then
  mkdir -p "$USER_BIN_DIR"
  wrapper_tmp="${TERRAFORM_WRAPPER}.tmp.$$"

  cat > "$wrapper_tmp" <<'WRAPPER'
#!/usr/bin/env bash
# PMWI TF004 managed wrapper. Keep this file in ~/.local/bin.
COURSE_TERRAFORM="${HOME}/clouddrive/bin/terraform"
if [[ ! -x "$COURSE_TERRAFORM" ]]; then
  echo "PMWI TF004: course Terraform binary is missing: $COURSE_TERRAFORM" >&2
  echo "Run the PMWI Cloud Shell Startup Rescue script again." >&2
  exit 127
fi
exec "$COURSE_TERRAFORM" "$@"
WRAPPER

  chmod 755 "$wrapper_tmp"
  mv -f "$wrapper_tmp" "$TERRAFORM_WRAPPER"
  hash -r 2>/dev/null || true
  pass "Installed managed wrapper: $TERRAFORM_WRAPPER"
else
  if [[ -x "$TERRAFORM_WRAPPER" ]]; then
    pass "Existing wrapper found: $TERRAFORM_WRAPPER"
  else
    warn "Wrapper is not installed (check-only mode)."
  fi
fi

section "4. VERIFY COMMAND SELECTION"

# Persist the managed PATH block only in repair mode. Check-only mode
# must not modify shell startup files.
if [[ "$CHECK_ONLY" -eq 0 ]]; then
  BASHRC="${HOME}/.bashrc"
  PATH_START='# BEGIN PMWI TF004 TERRAFORM PATH'
  if ! grep -Fq "$PATH_START" "$BASHRC" 2>/dev/null; then
    {
      echo "$PATH_START"
      echo 'case ":${PATH}:" in *":${HOME}/.local/bin:"*) ;; *) export PATH="${HOME}/.local/bin:${PATH}" ;; esac'
      echo '# END PMWI TF004 TERRAFORM PATH'
    } >> "$BASHRC"
  fi
  pass "Managed Terraform PATH block is present in ~/.bashrc."
else
  pass "Check-only mode: ~/.bashrc was not modified."
fi

# Put ~/.local/bin first in the current shell so command selection is verified.
case ":${PATH:-}:" in
  *":${USER_BIN_DIR}:"*) ;;
  *) export PATH="${USER_BIN_DIR}:${PATH:-}" ;;
esac
hash -r 2>/dev/null || true

selected="$(command -v terraform || true)"
selected_version="$(terraform version 2>/dev/null | head -n 1 || true)"

echo "Selected command: ${selected:-not found}"
echo "Selected version: ${selected_version:-not available}"
echo "Course binary:    $COURSE_TERRAFORM"
echo "System binary:    $(command -v /usr/local/bin/terraform 2>/dev/null || echo not found)"

[[ "$selected" == "$TERRAFORM_WRAPPER" ]] ||
  fatal "The terraform command does not resolve to the PMWI wrapper."
[[ "$selected_version" == "Terraform v${REQUIRED_VERSION}" ]] ||
  fatal "The selected terraform command is not version ${REQUIRED_VERSION}."

pass "The current shell selects Terraform ${REQUIRED_VERSION} through the PMWI wrapper."

section "5. AZURE CLI AND STUDENT ENVIRONMENT CHECKS"

if command -v az >/dev/null 2>&1; then
  pass "Azure CLI is installed."
  if az account show >/dev/null 2>&1; then
    sub_name="$(az account show --query name -o tsv 2>/dev/null || true)"
    sub_id="$(az account show --query id -o tsv 2>/dev/null || true)"
    tenant_id="$(az account show --query tenantId -o tsv 2>/dev/null || true)"
    echo "Active subscription: ${sub_name:-unknown}"
    echo "Subscription ID:    ${sub_id:-unknown}"
    echo "Tenant ID:          ${tenant_id:-unknown}"
    pass "Azure CLI has an authenticated account context."

    if [[ "$sub_name" == "Terraform" ]]; then
      pass "Expected course subscription 'Terraform' is selected."
    else
      warn "Active subscription is not 'Terraform'. No subscription change was made."
    fi
  else
    warn "Azure CLI is installed but no authenticated account is available."
    warn "Sign in through the Cloud Shell Azure account flow, then rerun this script."
  fi
else
  warn "Azure CLI (az) was not found."
fi

student_name="${USER:-}"
if [[ -n "$student_name" ]]; then
  expected_rg="rg-tf004-${student_name}"
  if command -v az >/dev/null 2>&1 && az account show >/dev/null 2>&1; then
    if az group show --name "$expected_rg" >/dev/null 2>&1; then
      rg_location="$(az group show --name "$expected_rg" --query location -o tsv 2>/dev/null || true)"
      echo "Student resource group: $expected_rg"
      echo "Resource group region:  ${rg_location:-unknown}"
      pass "The expected student resource group is accessible."
      [[ "$rg_location" == "norwayeast" ]] ||
        warn "Resource group region is '$rg_location', expected 'norwayeast'."
    else
      warn "Could not verify '$expected_rg'. Check the instructor's student-to-resource-group mapping."
    fi
  fi
fi

section "6. PRESERVE EXISTING CLOUD SHELL SETTINGS"

echo "Shell configuration:"
if [[ "$CHECK_ONLY" -eq 0 ]]; then
  echo "  - Added or confirmed the managed PMWI Terraform PATH block in ~/.bashrc."
else
  echo "  - Check-only mode: no shell startup file was modified."
fi
echo "No changes were made to:"
echo "  - ~/.bash_profile"
echo "  - PROMPT_COMMAND or shell history settings"
echo "  - Docker environment or Docker socket configuration"
echo "  - Existing aliases or prompt theme"
echo "  - Azure RBAC, resource groups, or subscription configuration"
echo "  - Terraform state, backends, or Azure resources"
pass "Existing settings were preserved except for the managed PATH block in ~/.bashrc during repair mode."

section "7. FINAL RESULT"

echo "Terraform command: $(command -v terraform)"
echo "Terraform version: $(terraform version | head -n 1)"
echo "Persistent binary: $COURSE_TERRAFORM"
echo "Wrapper:           $TERRAFORM_WRAPPER"
echo "Report:            $REPORT"

cat <<'NEXT'

NEXT ACTIONS
1. Run: command -v terraform
2. Run: terraform version
3. Close Cloud Shell completely and reopen it.
4. Run the same two commands in the fresh session.
5. Expected command: ~/.local/bin/terraform
6. Expected version: Terraform v1.12.2

If the fresh-session test fails, run this rescue script again and give
the instructor the report saved under ~/clouddrive/pmwi-logs.

This script does not run Terraform init, plan, apply, destroy, or import.
NEXT

pass "RESCUE COMPLETED."
