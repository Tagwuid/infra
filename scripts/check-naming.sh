#!/usr/bin/env bash
set -uo pipefail

STRICT_MODE="${NAMING_AUDIT_STRICT:-false}"
status=0
warn_count=0
fail_count=0

warn() {
  printf 'WARN: %s\n' "$1"
  warn_count=$((warn_count + 1))
}

fail() {
  if [[ "$STRICT_MODE" == "true" ]]; then
    printf 'FAIL: %s\n' "$1"
    fail_count=$((fail_count + 1))
  else
    warn "$1 (warning mode; set NAMING_AUDIT_STRICT=true to block)"
  fi
}

required_files=(main.tf variables.tf outputs.tf versions.tf README.md)
if [[ -d terraform/modules ]]; then
  while IFS= read -r -d '' module_dir; do
    module_name=$(basename "$module_dir")
    if [[ ! "$module_name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
      fail "module folder is not lowercase kebab-case: $module_dir"
    fi
    for required in "${required_files[@]}"; do
      if [[ ! -f "$module_dir/$required" ]]; then
        fail "module $module_dir is missing $required"
      fi
    done
  done < <(find terraform/modules -mindepth 2 -maxdepth 2 -type d -print0)
fi

if [[ -d .github/workflows ]]; then
  while IFS= read -r -d '' workflow; do
    base=$(basename "$workflow")
    if [[ ! "$base" =~ ^[a-z0-9]+(-[a-z0-9]+)*\.yml$ ]]; then
      fail "workflow filename is not lowercase kebab-case: $workflow"
    fi
  done < <(find .github/workflows -type f -name '*.yml' -print0)
fi

while IFS= read -r -d '' tf_file; do
  if grep -Eiq '[:=][[:space:]]*"latest"|\blatest\b' "$tf_file"; then
    fail "possible latest image tag in $tf_file"
  fi
  if grep -q 'name[[:space:]]*=[[:space:]]*"' "$tf_file" && ! grep -q 'google_' "$tf_file"; then
    warn "review resource name in $tf_file"
  fi
done < <(find terraform -type f -name '*.tf' -print0)

for tf_file in $(find terraform -type f -name '*.tf' 2>/dev/null); do
  resource_count=$(grep -Ec '^resource "' "$tf_file" || true)
  if (( resource_count > 0 )) && ! grep -q 'managed_by[[:space:]]*=' "$tf_file"; then
    warn "resource file may be missing required managed_by label: $tf_file"
  fi
done

printf 'Naming audit summary: %d WARN, %d FAIL (strict=%s)\n' "$warn_count" "$fail_count" "$STRICT_MODE"
if (( fail_count > 0)); then
  exit 1
fi
