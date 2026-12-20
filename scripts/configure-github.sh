#!/usr/bin/env bash
# Configure GitHub for Tagwuid/infra: ruleset status checks, Environments and
# Actions variables. Needs a repository ADMIN token (gh auth login).
# Default is a dry run that prints each call; pass --apply to execute.
#
# Values are read from the environment so nothing project-specific is committed:
#   GCP_PROJECT_ID   e.g. tagwuid-dev
#   WIF_PROVIDER     output provider_name of terraform/bootstrap/wif
#   TF_PLAN_SA       output plan_service_account_email
#   TF_APPLY_SA      output apply_service_account_email
#   DEV_REVIEWERS    space-separated GitHub user IDs (numbers) allowed to approve dev applies
# It also sets DEV_APPROVAL_CONFIGURED=true once environment dev has reviewers.
# Secrets are NOT set by this script. Set them by hand (see docs/operations/bootstrap.md).
set -euo pipefail

REPO="${REPO:-Tagwuid/infra}"
MODE="dry-run"
[[ "${1:-}" == "--apply" ]] && MODE="apply"

run() {
  if [[ "$MODE" == "apply" ]]; then "$@"; else printf 'DRY-RUN:'; printf ' %q' "$@"; printf '\n'; fi
}

PY=""
for candidate in python3 python; do
  if "$candidate" -c 'import json' >/dev/null 2>&1; then PY="$candidate"; break; fi
done
[[ -n "$PY" ]] || { echo "python 3 is required" >&2; exit 1; }

require() { [[ -n "${!1:-}" ]] || { echo "missing environment variable $1" >&2; exit 1; }; }
for v in GCP_PROJECT_ID WIF_PROVIDER TF_PLAN_SA TF_APPLY_SA DEV_REVIEWERS; do require "$v"; done

# 1. Actions variables (non-secret).
run gh variable set GCP_PROJECT_ID  --repo "$REPO" --body "$GCP_PROJECT_ID"
run gh variable set TF_STATE_BUCKET --repo "$REPO" --body "${GCP_PROJECT_ID}-tfstate"
run gh variable set WIF_PROVIDER    --repo "$REPO" --body "$WIF_PROVIDER"
run gh variable set TF_PLAN_SA      --repo "$REPO" --body "$TF_PLAN_SA"
run gh variable set TF_APPLY_SA     --repo "$REPO" --body "$TF_APPLY_SA"

# 2. Environment dev-plan: read-only plans from PRs and main, no reviewers.
run gh api --method PUT "repos/${REPO}/environments/dev-plan" --input - <<'JSON'
{ "deployment_branch_policy": null }
JSON

# 3. Environment dev: required reviewers, deployments from main only.
read -r -a reviewer_ids <<<"$DEV_REVIEWERS"
reviewers_json="$(printf '%s\n' "${reviewer_ids[@]}" | "$PY" -c 'import json,sys; print(json.dumps([{"type":"User","id":int(l)} for l in sys.stdin if l.strip()]))')"
run gh api --method PUT "repos/${REPO}/environments/dev" --input - <<JSON
{
  "wait_timer": 0,
  "prevent_self_review": false,
  "reviewers": ${reviewers_json},
  "deployment_branch_policy": { "protected_branches": false, "custom_branch_policies": true }
}
JSON
run gh api --method POST "repos/${REPO}/environments/dev/deployment-branch-policies" -f name=main -f type=branch
# The apply and deploy workflows refuse to run until this is set, so a missing
# reviewer rule can never turn into an unreviewed apply.
run gh variable set DEV_APPROVAL_CONFIGURED --repo "$REPO" --body true

# 4. Require the PR checks on main through the existing ruleset "Protect main".
#    The check names are the job names of .github/workflows/terraform-pr.yml.
ruleset_id="$(gh api "repos/${REPO}/rulesets" -q '.[] | select(.name=="Protect main") | .id')"
[[ -n "$ruleset_id" ]] || { echo "ruleset 'Protect main' not found" >&2; exit 1; }
current="$(gh api "repos/${REPO}/rulesets/${ruleset_id}")"
updated="$("$PY" - "$current" <<'PY'
import json, sys
rs = json.loads(sys.argv[1])
rules = [r for r in rs["rules"] if r["type"] != "required_status_checks"]
rules.append({
    "type": "required_status_checks",
    "parameters": {
        "strict_required_status_checks_policy": True,
        "do_not_enforce_on_create": False,
        "required_status_checks": [
            {"context": "terraform / static checks"},
            {"context": "terraform / plan dev"},
        ],
    },
})
print(json.dumps({"rules": rules}))
PY
)"
run gh api --method PUT "repos/${REPO}/rulesets/${ruleset_id}" --input - <<<"$updated"

echo "Done ($MODE). Code-owner review stays off until the CODEOWNERS handles are confirmed."
