#!/usr/bin/env bash
#
# PMWI Terraform Associate 004
# STUDENT CLOUD SHELL STARTUP SETUP
#
# Run once at the beginning of the course from Azure Cloud Shell (Bash).
#
#   chmod +x PMWI-TF004-Student-Startup-Setup.sh
#   ./PMWI-TF004-Student-Startup-Setup.sh
#
# Optional:
#   ./PMWI-TF004-Student-Startup-Setup.sh --check-only
#   STUDENT_RESOURCE_GROUP=rg-tf004-student01 ./PMWI-TF004-Student-Startup-Setup.sh
#
# This script:
#   - Requires Azure Cloud Shell Linux on x86_64.
#   - Uses persistent ~/clouddrive storage.
#   - Installs/verifies the course-pinned Terraform CLI 1.12.2.
#   - Verifies the downloaded archive against HashiCorp's SHA256SUMS file.
#   - Installs a wrapper at ~/.local/bin/terraform so the course version
#     takes precedence over the Cloud Shell system Terraform.
#   - Checks Azure CLI sign-in, subscription and the student's resource group.
#   - Produces a report under ~/clouddrive/pmwi-logs.
#
# It DOES:
#   - Add a managed PMWI Terraform PATH block to ~/.bashrc during setup mode.
#   - Install the course-pinned Terraform binary and wrapper in persistent storage.
#
# It does NOT:
#   - Modify .bash_profile, PROMPT_COMMAND, aliases or Docker settings.
#   - Change Azure subscriptions or permissions.
#   - Create, modify or delete Azure resources.
#   - Run terraform init, plan, apply, destroy, import or state commands.
#   - Configure a remote backend or create Terraform state.
#   - Make persistent changes when run with --check-only.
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
readonly EXPECTED_SUBSCRIPTION="Terraform"
readonly EXPECTED_REGION="norwayeast"

CHECK_ONLY=0
case "${1:-}" in
  "") ;;
  --check-only) CHECK_ONLY=1 ;;
  --help|-h)
    sed -n '2,43p' "$0"
    exit 0
    ;;
  *)
    echo "Usage: $0 [--check-only]" >&2
    exit 2
    ;;
esac

timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$LOG_DIR"
REPORT="${LOG_DIR}/student-startup-${USER:-student}-${timestamp}.txt"
exec > >(tee -a "$REPORT") 2>&1

pass() { printf '[PASS] %s\n' "$*"; }
warn() { printf '[ACTION] %s\n' "$*"; }
fail() { printf '[FAIL] %s\n' "$*"; }
section() { printf '\n========== %s ==========\n' "$*"; }
fatal() {
  fail "$*"
  echo "Setup stopped. Report: $REPORT"
  exit 1
}

section "PMWI TF004 STUDENT STARTUP SETUP"
echo "Date (UTC):       $timestamp"
echo "Student login:    ${USER:-unknown}"
echo "Required version: Terraform v${REQUIRED_VERSION}"
echo "Mode:             $([[ $CHECK_ONLY -eq 1 ]] && echo CHECK ONLY || echo SETUP)"
echo "Report:           $REPORT"

section "1. CHECK CLOUD SHELL"
[[ -n "${HOME:-}" && -d "$HOME" ]] || fatal "Home directory is unavailable."
[[ "$(uname -s)" == "Linux" ]] || fatal "Run this script in Azure Cloud Shell Bash (Linux)."
case "$(uname -m)" in
  x86_64|amd64) pass "Linux AMD64 environment detected." ;;
  *) fatal "Unsupported architecture: $(uname -m). Contact the instructor." ;;
esac

if [[ -d "$HOME/clouddrive" && -w "$HOME/clouddrive" ]]; then
  pass "Persistent ~/clouddrive is mounted and writable."
else
  fatal "Persistent ~/clouddrive is unavailable. Complete Cloud Shell storage setup, then rerun."
fi

section "2. CHECK OR INSTALL TERRAFORM ${REQUIRED_VERSION}"
binary_ok=0
if [[ -x "$COURSE_TERRAFORM" ]]; then
  direct_version="$("$COURSE_TERRAFORM" version 2>/dev/null | head -n 1 || true)"
  if [[ "$direct_version" == "Terraform v${REQUIRED_VERSION}" ]]; then
    pass "Course Terraform binary is already installed: $direct_version"
    binary_ok=1
  else
    warn "Existing course binary reports '${direct_version:-no version output}'. It will be replaced."
  fi
else
  warn "Course Terraform binary is not installed yet."
fi

if [[ "$binary_ok" -eq 0 ]]; then
  [[ "$CHECK_ONLY" -eq 0 ]] || fatal "Check-only mode: Terraform ${REQUIRED_VERSION} is missing or incorrect."
  command -v curl >/dev/null 2>&1 || fatal "curl is required."
  command -v unzip >/dev/null 2>&1 || fatal "unzip is required."
  command -v sha256sum >/dev/null 2>&1 || fatal "sha256sum is required."

  mkdir -p "$COURSE_BIN_DIR" "$DOWNLOAD_DIR"
  archive="${DOWNLOAD_DIR}/terraform_${REQUIRED_VERSION}_linux_amd64.zip"
  checksums="${DOWNLOAD_DIR}/terraform_${REQUIRED_VERSION}_SHA256SUMS"

  echo "Downloading official HashiCorp Terraform ${REQUIRED_VERSION}..."
  curl --fail --location --silent --show-error \
    "${RELEASE_BASE}/terraform_${REQUIRED_VERSION}_linux_amd64.zip" \
    --output "$archive"
  curl --fail --location --silent --show-error \
    "${RELEASE_BASE}/terraform_${REQUIRED_VERSION}_SHA256SUMS" \
    --output "$checksums"

  (
    cd "$DOWNLOAD_DIR"
    grep "terraform_${REQUIRED_VERSION}_linux_amd64.zip$" "$(basename "$checksums")" |
      sha256sum --check -
  ) || fatal "Terraform archive checksum verification failed."

  unzip -o "$archive" -d "$COURSE_BIN_DIR" >/dev/null
  chmod 755 "$COURSE_TERRAFORM"

  direct_version="$("$COURSE_TERRAFORM" version 2>/dev/null | head -n 1 || true)"
  [[ "$direct_version" == "Terraform v${REQUIRED_VERSION}" ]] ||
    fatal "Installed binary did not report Terraform v${REQUIRED_VERSION}."

  pass "Terraform ${REQUIRED_VERSION} installed and checksum-verified."
fi

section "3. CONFIGURE THE TERRAFORM COMMAND"
if [[ "$CHECK_ONLY" -eq 0 ]]; then
  mkdir -p "$USER_BIN_DIR"
  temp_wrapper="${TERRAFORM_WRAPPER}.tmp.$$"
  cat > "$temp_wrapper" <<'WRAPPER'
#!/usr/bin/env bash
# PMWI TF004 managed wrapper. Routes Terraform to the persistent course binary.
COURSE_TERRAFORM="${HOME}/clouddrive/bin/terraform"
if [[ ! -x "$COURSE_TERRAFORM" ]]; then
  echo "PMWI TF004: course Terraform binary is missing: $COURSE_TERRAFORM" >&2
  echo "Rerun the PMWI student startup setup script." >&2
  exit 127
fi
exec "$COURSE_TERRAFORM" "$@"
WRAPPER
  chmod 755 "$temp_wrapper"
  mv -f "$temp_wrapper" "$TERRAFORM_WRAPPER"
  pass "Installed Terraform wrapper in ~/.local/bin."
else
  [[ -x "$TERRAFORM_WRAPPER" ]] || fatal "Check-only mode: the PMWI Terraform wrapper is missing."
  pass "PMWI Terraform wrapper exists."
fi

# Persist the managed PATH block only in setup mode. Check-only mode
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
[[ "$selected" == "$TERRAFORM_WRAPPER" ]] || fatal "terraform does not resolve to ~/.local/bin/terraform."
[[ "$selected_version" == "Terraform v${REQUIRED_VERSION}" ]] || fatal "The selected Terraform version is not ${REQUIRED_VERSION}."
pass "The current shell is using Terraform ${REQUIRED_VERSION}."

section "4. CHECK AZURE LOGIN AND COURSE SUBSCRIPTION"
if ! command -v az >/dev/null 2>&1; then
  warn "Azure CLI was not found. Contact the instructor."
else
  pass "Azure CLI is installed."
  if az account show >/dev/null 2>&1; then
    active_subscription="$(az account show --query name --output tsv 2>/dev/null || true)"
    echo "Active subscription: ${active_subscription:-unknown}"
    if [[ "$active_subscription" == "$EXPECTED_SUBSCRIPTION" ]]; then
      pass "Correct course subscription is selected: ${EXPECTED_SUBSCRIPTION}."
    else
      warn "Expected subscription '${EXPECTED_SUBSCRIPTION}', but active subscription is '${active_subscription:-unknown}'."
      warn "The script has not changed your subscription. Follow the instructor's directions."
    fi
  else
    warn "Azure CLI is not signed in. Complete the Cloud Shell sign-in process and rerun this script."
  fi
fi

section "5. CHECK THE STUDENT RESOURCE GROUP"
student_rg="${STUDENT_RESOURCE_GROUP:-}"
if [[ -z "$student_rg" ]]; then
  # Default mapping for the PMWI studentNN accounts.
  if [[ "${USER:-}" =~ ^student[0-9]+$ ]]; then
    student_rg="rg-tf004-${USER}"
  else
    warn "Could not infer the resource group from login '${USER:-unknown}'."
    warn "If instructed, rerun with STUDENT_RESOURCE_GROUP=your-allocated-resource-group."
  fi
fi

if [[ -n "$student_rg" ]] && command -v az >/dev/null 2>&1 && az account show >/dev/null 2>&1; then
  echo "Expected resource group: $student_rg"
  if az group show --name "$student_rg" >/dev/null 2>&1; then
    rg_region="$(az group show --name "$student_rg" --query location --output tsv 2>/dev/null || true)"
    pass "Resource group is accessible: $student_rg."
    echo "Resource group region: ${rg_region:-unknown}"
    if [[ "${rg_region,,}" == "$EXPECTED_REGION" ]]; then
      pass "Resource group is in Norway East."
    else
      warn "Expected region '${EXPECTED_REGION}', found '${rg_region:-unknown}'. Ask the instructor to verify your allocation."
    fi
  else
    warn "Cannot access '$student_rg'. Ask the instructor to check your allocation and RBAC permissions."
  fi
fi

section "6. COURSE WORKING DIRECTORY"
course_dir="${HOME}/clouddrive/terraform-004"
if [[ "$CHECK_ONLY" -eq 0 ]]; then
  mkdir -p "$course_dir"
fi
if [[ -d "$course_dir" ]]; then
  pass "Course working directory is available: $course_dir"
else
  warn "Course working directory has not been created."
fi

section "7. SAFETY AND COURSE STATE"
echo "Shell configuration:"
if [[ "$CHECK_ONLY" -eq 0 ]]; then
  echo "  - Added or confirmed the managed PMWI Terraform PATH block in ~/.bashrc."
else
  echo "  - Check-only mode: no shell startup file was modified."
fi
echo "  - .bash_profile, PROMPT_COMMAND, aliases and Docker settings were not modified."
echo "Azure and Terraform safety:"
echo "  - No Azure resources were created, changed or deleted."
echo "  - Azure RBAC and subscription settings were not changed."
echo "  - Terraform init, plan, apply, destroy, import and state commands were not run."
echo "  - Remote state was not configured."
pass "No infrastructure deployment or Terraform state operation was performed."

section "8. RESULT AND NEXT STEPS"
echo "Terraform command: $(command -v terraform)"
echo "Terraform version: $(terraform version | head -n 1)"
echo "Course binary:     $COURSE_TERRAFORM"
echo "Working directory: $course_dir"
echo "Report:            $REPORT"

cat <<'NEXT'

STUDENT ACTIONS
1. Check the displayed Terraform version is exactly 1.12.2.
2. Close Cloud Shell completely and reopen it.
3. Run:
     command -v terraform
     terraform version
4. Confirm the command is ~/.local/bin/terraform and the version is 1.12.2.
5. If the fresh-session check fails, rerun this setup script and give the
   instructor the report saved in ~/clouddrive/pmwi-logs.
6. Do not run terraform init, plan or apply until instructed in Lab01.

The Terraform "out of date" notification is informational. Do not upgrade
the CLI: this course requires Terraform 1.12.2.
NEXT

pass "STUDENT STARTUP SETUP COMPLETED."
