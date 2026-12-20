#!/usr/bin/env bash
# Summarize a Terraform plan for review (rule 12): delete/replace, IAM changes,
# public access and cost-bearing resources. Input: `terraform show -json` and
# `terraform show -no-color` outputs. Sensitive values are already redacted.
set -euo pipefail

plan_json="$1"
plan_txt="$2"

jq_list() {
  local out
  out="$(jq -r "$1" "$plan_json" | head -n 50)"
  # shellcheck disable=SC2016 # literal backticks for Markdown
  if [[ -z "$out" ]]; then echo "- none"; else sed 's/^/- `/; s/$/`/' <<<"$out"; fi
}

changes='[.resource_changes[]? | select(.change.actions != ["no-op"] and .change.actions != ["read"])]'

echo "## Terraform plan: environments/dev"
echo
jq -r "$changes"' | "Create: \(map(select(.change.actions == ["create"])) | length) · Update: \(map(select(.change.actions == ["update"])) | length) · Replace: \(map(select(.change.actions | contains(["delete","create"]))) | length) · Delete: \(map(select(.change.actions == ["delete"])) | length)"' "$plan_json"
echo

echo "### Delete or replace (stop and check)"
jq_list "$changes"' | map(select(.change.actions | index("delete"))) | .[] | "\(.address) [\(.change.actions | join("/"))]"'
echo

echo "### IAM changes"
jq_list "$changes"' | map(select(.type | test("_iam_|iam_member|iam_binding|iam_policy"))) | .[] | "\(.address) [\(.change.actions | join("/"))] \(.change.after.role // "")"'
echo

echo "### Public access (allUsers / allAuthenticatedUsers)"
jq_list "$changes"' | map(select((.change.after.member // "") | test("allUsers|allAuthenticatedUsers"))) | .[] | .address'
echo

echo "### Cost-bearing resources"
jq_list "$changes"' | map(select(.type | test("^(google_sql_database_instance|google_redis_instance|google_cloud_run_v2_service|cloudflare_r2_bucket)$"))) | .[] | "\(.address) [\(.change.actions | join("/"))]"'
echo

echo "<details><summary>Full plan (sensitive values redacted, truncated)</summary>"
echo
echo '```'
head -c 55000 "$plan_txt"
echo
echo '```'
echo "</details>"
