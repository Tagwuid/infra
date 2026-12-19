#!/usr/bin/env bash
set -uo pipefail

PROJECT_ID="tagwuid-dev"
STATE_BUCKET="tagwuid-dev-tfstate"
REQUIRED_APIS=(
  serviceusage.googleapis.com
  cloudresourcemanager.googleapis.com
  iam.googleapis.com
  iamcredentials.googleapis.com
  sts.googleapis.com
  compute.googleapis.com
  servicenetworking.googleapis.com
  run.googleapis.com
  artifactregistry.googleapis.com
  secretmanager.googleapis.com
  sqladmin.googleapis.com
  redis.googleapis.com
  cloudtasks.googleapis.com
  monitoring.googleapis.com
  logging.googleapis.com
  storage.googleapis.com
)

pass_count=0
fail_count=0

check_pass() {
  printf 'PASS: %s\n' "$1"
  pass_count=$((pass_count + 1))
}

check_fail() {
  printf 'FAIL: %s\n' "$1"
  fail_count=$((fail_count + 1))
}

if command -v gcloud >/dev/null 2>&1; then
  check_pass "gcloud CLI is installed"
else
  check_fail "gcloud CLI is not installed"
fi

if gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null | grep -q .; then
  check_pass "gcloud has an active authenticated account"
else
  check_fail "gcloud has no active authenticated account"
fi

if gcloud projects describe "$PROJECT_ID" --format='value(projectId)' >/dev/null 2>&1; then
  check_pass "project $PROJECT_ID exists"
else
  check_fail "project $PROJECT_ID does not exist or is inaccessible"
fi

billing_account=$(gcloud billing projects describe "$PROJECT_ID" --format='value(billingAccountName)' 2>/dev/null || true)
if [[ -n "$billing_account" && "$billing_account" != "" ]]; then
  check_pass "project $PROJECT_ID has a billing account"
else
  check_fail "project $PROJECT_ID has no linked billing account"
fi

for permission in \
  resourcemanager.projects.getIamPolicy \
  serviceusage.services.use \
  storage.buckets.create \
  iam.serviceAccounts.create; do
  if gcloud projects test-iam-permissions "$PROJECT_ID" --permissions="$permission" --format='value(permissions)' 2>/dev/null | grep -q .; then
    check_pass "permission $permission"
  else
    check_fail "permission $permission"
  fi
done

for api in "${REQUIRED_APIS[@]}"; do
  state=$(gcloud services list --project="$PROJECT_ID" --filter="config.name=$api" --format='value(config.name)' 2>/dev/null || true)
  if [[ "$state" == "$api" ]]; then
    check_pass "API enabled: $api"
  else
    check_fail "API disabled or inaccessible: $api"
  fi
done

if gcloud storage buckets describe "gs://$STATE_BUCKET" --format='value(name)' >/dev/null 2>&1; then
  check_pass "state bucket gs://$STATE_BUCKET exists"
else
  check_fail "state bucket gs://$STATE_BUCKET is missing or inaccessible"
fi

printf '\nSummary: %d PASS, %d FAIL\n' "$pass_count" "$fail_count"
if (( fail_count > 0)); then
  exit 1
fi
