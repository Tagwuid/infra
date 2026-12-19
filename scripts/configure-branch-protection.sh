#!/usr/bin/env bash
set -euo pipefail

# READY-BUT-NOT-EXECUTED. Run only after GitHub authentication and owner approval.
OWNER="Tagwuid"
REPO="infra"
BRANCH="main"

gh api --method PUT \
  -H "Accept: application/vnd.github+json" \
  "/repos/${OWNER}/${REPO}/branches/${BRANCH}/protection" \
  --input - <<'JSON'
{
  "required_status_checks": {
    "strict": true,
    "contexts": [
      "terraform-fmt",
      "terraform-validate",
      "terraform-plan"
    ]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": true,
    "required_approving_review_count": 1
  },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true
}
JSON
