#!/usr/bin/env bash
# Read-only checks before the first bootstrap apply. Changes nothing.
# Usage: PROJECT_ID=tagwuid-dev scripts/preflight.sh
set -uo pipefail

PROJECT_ID="${PROJECT_ID:-tagwuid-dev}"
STATE_BUCKET="${STATE_BUCKET:-${PROJECT_ID}-tfstate}"
EXPECTED_TERRAFORM="$(cat "$(dirname "$0")/../.terraform-version" 2>/dev/null || echo unknown)"

# APIs that must be enabled by hand once: Terraform needs them to enable everything else.
MANUAL_APIS=(serviceusage.googleapis.com cloudresourcemanager.googleapis.com)
# APIs the two bootstrap stacks call before project-services (Z1) runs in CI.
BOOTSTRAP_APIS=(storage.googleapis.com iam.googleapis.com iamcredentials.googleapis.com sts.googleapis.com)

pass_count=0
fail_count=0
pass() { printf 'PASS: %s\n' "$1"; pass_count=$((pass_count + 1)); }
fail() { printf 'FAIL: %s\n' "$1"; fail_count=$((fail_count + 1)); }

if command -v terraform >/dev/null 2>&1; then
  actual="$(terraform version | head -n 1 | sed 's/^Terraform v//')"
  if [[ "$actual" == "$EXPECTED_TERRAFORM" ]]; then pass "terraform $actual"; else fail "terraform is $actual, expected $EXPECTED_TERRAFORM"; fi
else
  fail "terraform is not installed"
fi

if ! command -v gcloud >/dev/null 2>&1; then
  fail "gcloud CLI is not installed"
  printf '\nSummary: %d PASS, %d FAIL\n' "$pass_count" "$fail_count"
  exit 1
fi
pass "gcloud CLI is installed"

account="$(gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null | head -n 1)"
if [[ -n "$account" ]]; then pass "gcloud account is active"; else fail "no active gcloud account (gcloud auth login)"; fi

if gcloud auth application-default print-access-token >/dev/null 2>&1; then
  pass "Application Default Credentials exist"
else
  fail "no Application Default Credentials (gcloud auth application-default login)"
fi

if gcloud projects describe "$PROJECT_ID" --format='value(projectId)' >/dev/null 2>&1; then
  pass "project $PROJECT_ID exists and is visible"
else
  fail "project $PROJECT_ID does not exist or is not visible"
fi

billing_enabled="$(gcloud billing projects describe "$PROJECT_ID" --format='value(billingEnabled)' 2>/dev/null || true)"
if [[ "$billing_enabled" == "True" ]]; then pass "billing is enabled"; else fail "billing is not enabled or not visible"; fi

for permission in \
  resourcemanager.projects.getIamPolicy \
  resourcemanager.projects.setIamPolicy \
  serviceusage.services.enable \
  storage.buckets.create \
  iam.serviceAccounts.create \
  iam.workloadIdentityPools.create; do
  granted="$(gcloud projects test-iam-permissions "$PROJECT_ID" --permissions="$permission" --format='value(permissions)' 2>/dev/null || true)"
  if [[ -n "$granted" ]]; then pass "you have $permission"; else fail "you lack $permission"; fi
done

enabled="$(gcloud services list --enabled --project="$PROJECT_ID" --format='value(config.name)' 2>/dev/null || true)"
for api in "${MANUAL_APIS[@]}" "${BOOTSTRAP_APIS[@]}"; do
  if grep -qx "$api" <<<"$enabled"; then pass "API enabled: $api"; else fail "API not enabled: $api"; fi
done

if gcloud storage buckets describe "gs://${STATE_BUCKET}" --format='value(name)' >/dev/null 2>&1; then
  pass "state bucket gs://${STATE_BUCKET} exists (Z2 already applied)"
else
  printf 'INFO: state bucket gs://%s does not exist yet (expected before Z2)\n' "$STATE_BUCKET"
fi

printf '\nSummary: %d PASS, %d FAIL\n' "$pass_count" "$fail_count"
(( fail_count == 0 ))
