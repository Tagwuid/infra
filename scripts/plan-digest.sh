#!/usr/bin/env bash
# Print a SHA-256 digest of the set of changes in a plan: every resource address
# with its actions (no-op and read are ignored). Used by terraform-apply.yml to
# check that the apply job's plan is the one the reviewer saw.
# Input: `terraform show -json <planfile>` output.
set -euo pipefail

jq -cS '[.resource_changes[]?
        | select(.change.actions != ["no-op"] and .change.actions != ["read"])
        | {address, actions: .change.actions}]
       | sort_by(.address)' "$1" | sha256sum | cut -d' ' -f1
