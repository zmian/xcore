#!/usr/bin/env bash
# Ensures COMPONENT_INDEX.md matches domain folder count in Swift/Components.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INDEX="$ROOT/docs/architecture/COMPONENT_INDEX.md"
COMPONENTS="$ROOT/Sources/Xcore/Swift/Components"

live_count="$(find "$COMPONENTS" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
doc_count="$(rg -o 'Total: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_count" ]]; then
  echo "Could not read Total from COMPONENT_INDEX.md"
  exit 1
fi

if [[ "$live_count" != "$doc_count" ]]; then
  echo "Component index out of date: $live_count domain folder(s), index says $doc_count"
  echo "Update docs/architecture/COMPONENT_INDEX.md"
  exit 1
fi

table_rows="$(rg '^\| `[^`]+` \|' "$INDEX" | wc -l | tr -d ' ')"
if [[ "$table_rows" != "$doc_count" ]]; then
  echo "COMPONENT_INDEX.md table has $table_rows rows, Total says $doc_count"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link COMPOSITE_REGISTRATION.md (FeatureFlag composite)"
  exit 1
fi

if ! rg -q 'ANALYTICS_COMPONENT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link ANALYTICS_COMPONENT.md (Analytics domain / T-309)"
  exit 1
fi

if ! rg -q 'FEATURE_FLAG_COMPONENT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link FEATURE_FLAG_COMPONENT.md (FeatureFlag domain / T-310)"
  exit 1
fi

if ! rg -q 'DATA_STATUS_COMPONENT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link DATA_STATUS_COMPONENT.md (DataStatus domain / T-314)"
  exit 1
fi

for domain_doc in MONEY_COMPONENT APP_ERROR_COMPONENT ASSETS_COMPONENT CONCURRENCY_COMPONENT CONFIGURATION_COMPONENT ENCODING_COMPONENT TRANSFORMER_COMPONENT; do
  if ! rg -q "$domain_doc" "$INDEX"; then
    echo "COMPONENT_INDEX.md must link ${domain_doc}.md"
    exit 1
  fi
done

if ! rg -q 'DATE_LEGACY_FORMAT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link DATE_LEGACY_FORMAT.md (DatesTimers / P-002)"
  exit 1
fi

if ! rg -q 'CACHE_COMPONENT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link CACHE_COMPONENT.md (Cache domain / T-297)"
  exit 1
fi

if ! rg -q 'VALIDATION_COMPONENT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link VALIDATION_COMPONENT.md (Validation domain / T-298)"
  exit 1
fi

if ! rg -q 'COMBINE_COMPONENT' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link COMBINE_COMPONENT.md (Combine domain / T-299)"
  exit 1
fi

if ! rg -q 'SENDABLE_PRIMITIVES' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link SENDABLE_PRIMITIVES.md (root primitives / T-303)"
  exit 1
fi

if ! rg -q 'COMPONENT_INDEXES' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link COMPONENT_INDEXES.md hub"
  exit 1
fi

if ! rg -q 'COMPONENT_DOMAIN_SSOT_MESH' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link COMPONENT_DOMAIN_SSOT_MESH.md (T-313)"
  exit 1
fi

if ! rg -q 'SWIFT_COMPONENT_ROOT_PRIMITIVES' "$INDEX"; then
  echo "COMPONENT_INDEX.md must link SWIFT_COMPONENT_ROOT_PRIMITIVES.md (T-331)"
  exit 1
fi

PRIMITIVES_DOC="$ROOT/docs/architecture/SWIFT_COMPONENT_ROOT_PRIMITIVES.md"
live_root="$(find "$COMPONENTS" -maxdepth 1 -name '*.swift' | wc -l | tr -d ' ')"
doc_root="$(awk '/^## Root primitives/,/^Place new/' "$INDEX" | rg -o 'Total: [0-9]+' | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_root" || "$live_root" != "$doc_root" ]]; then
  echo "Swift component root primitives out of date: $live_root file(s), index says ${doc_root:-?} (T-331)"
  exit 1
fi

while IFS= read -r swift_file; do
  base="$(basename "$swift_file" .swift)"
  if ! rg -qF "\`${base}\`" "$PRIMITIVES_DOC"; then
    echo "SWIFT_COMPONENT_ROOT_PRIMITIVES.md must list \`${base}\` (T-331)"
    exit 1
  fi
done < <(find "$COMPONENTS" -maxdepth 1 -name '*.swift' | sort)

echo "Component index audit passed ($live_count domains, $live_root root primitives)."