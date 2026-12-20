#!/usr/bin/env bash
# Naming and convention checks from the team plan, section 6.2.
# Findings in Zeyad-owned paths fail the run; findings in other owners' paths are
# warnings (they are reported to the owner, not changed here).
# NAMING_STRICT=false reports failures without failing the run (used by CI until
# every foundation branch is merged).
set -euo pipefail

strict="${NAMING_STRICT:-true}"

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

warn_count=0
fail_count=0
expected_tf="$(tr -d '[:space:]' < .terraform-version)"

owned_by_zeyad() {
  case "$1" in
    terraform/bootstrap/* | terraform/environments/* | terraform/modules/foundation/* | .github/* | scripts/*) return 0 ;;
    *) return 1 ;;
  esac
}

report() {
  local path="$1" message="$2"
  if owned_by_zeyad "$path"; then
    printf 'FAIL: %s: %s\n' "$path" "$message"
    fail_count=$((fail_count + 1))
  else
    printf 'WARN: %s: %s (owner must fix)\n' "$path" "$message"
    warn_count=$((warn_count + 1))
  fi
}

# Module folders: kebab-case with the five standard files.
while IFS= read -r -d '' module_dir; do
  name="$(basename "$module_dir")"
  [[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || report "$module_dir" "module folder is not kebab-case"
  for required in main.tf variables.tf outputs.tf versions.tf README.md; do
    [[ -f "$module_dir/$required" ]] || report "$module_dir" "missing $required"
  done
done < <(find terraform/modules -mindepth 2 -maxdepth 2 -type d -print0 2>/dev/null)

# Workflow files: kebab-case .yml.
while IFS= read -r -d '' workflow; do
  [[ "$(basename "$workflow")" =~ ^[a-z0-9]+(-[a-z0-9]+)*\.yml$ ]] || report "$workflow" "workflow file name is not kebab-case .yml"
done < <(find .github/workflows -type f \( -name '*.yml' -o -name '*.yaml' \) -print0 2>/dev/null)

while IFS= read -r -d '' tf_file; do
  # Terraform identifiers: snake_case.
  while IFS= read -r ident; do
    [[ "$ident" =~ ^[a-z][a-z0-9_]*$ ]] || report "$tf_file" "identifier '$ident' is not snake_case"
  done < <(sed -nE 's/^(resource|data)[[:space:]]+"[^"]+"[[:space:]]+"([^"]+)".*/\2/p; s/^(variable|output|module)[[:space:]]+"([^"]+)".*/\2/p' "$tf_file")

  # Primitive roles are never allowed (validation deny-lists that name them are fine).
  if grep -E '"roles/(owner|editor|viewer)"' "$tf_file" | grep -vE 'condition[[:space:]]*=' >/dev/null; then
    report "$tf_file" "primitive role (owner/editor/viewer)"
  fi

  # Never deploy :latest images.
  if grep -nE '(docker\.pkg\.dev|gcr\.io)[^"]*:latest"' "$tf_file" >/dev/null; then
    report "$tf_file" "image reference uses :latest"
  fi

  # Exact Terraform pin equal to .terraform-version.
  if grep -qE '^[[:space:]]*required_version' "$tf_file"; then
    grep -qE "required_version[[:space:]]*=[[:space:]]*\"= ${expected_tf//./\\.}\"" "$tf_file" \
      || report "$tf_file" "required_version is not \"= ${expected_tf}\""
  fi
done < <(find terraform -type f -name '*.tf' -not -path '*/.terraform/*' -print0 2>/dev/null)

printf 'Naming audit: %d FAIL, %d WARN (strict=%s)\n' "$fail_count" "$warn_count" "$strict"
[[ "$strict" != "true" ]] || (( fail_count == 0 ))
