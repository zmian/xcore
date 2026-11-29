#!/usr/bin/env bash
# Ensures COCOA_COMPONENT_INDEX.md matches domain folder count in Cocoa/Components.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INDEX="$ROOT/docs/architecture/COCOA_COMPONENT_INDEX.md"
COMPONENTS="$ROOT/Sources/Xcore/Cocoa/Components"

live_count="$(find "$COMPONENTS" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
doc_count="$(rg -o 'Total: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_count" ]]; then
  echo "Could not read Total from COCOA_COMPONENT_INDEX.md"
  exit 1
fi

if [[ "$live_count" != "$doc_count" ]]; then
  echo "Cocoa component index out of date: $live_count domain folder(s), index says $doc_count"
  echo "Update docs/architecture/COCOA_COMPONENT_INDEX.md"
  exit 1
fi

table_rows="$(rg '^\| `[^`]+` \|' "$INDEX" | wc -l | tr -d ' ')"
if [[ "$table_rows" != "$doc_count" ]]; then
  echo "COCOA_COMPONENT_INDEX.md table has $table_rows rows, Total says $doc_count"
  exit 1
fi

if ! rg -q 'UIImage_COMPONENT' "$INDEX"; then
  echo "COCOA_COMPONENT_INDEX.md must link UIImage_COMPONENT.md (UIImage domain / T-311)"
  exit 1
fi

for domain_doc in HUD_COMPONENT SWIZZLE_COMPONENT; do
  if ! rg -q "$domain_doc" "$INDEX"; then
    echo "COCOA_COMPONENT_INDEX.md must link ${domain_doc}.md (T-319)"
    exit 1
  fi
done

if ! rg -q 'COMPONENT_INDEXES' "$INDEX"; then
  echo "COCOA_COMPONENT_INDEX.md must link COMPONENT_INDEXES.md hub"
  exit 1
fi

if ! rg -q 'COCOA_COMPONENT_ROOT_PRIMITIVES' "$INDEX"; then
  echo "COCOA_COMPONENT_INDEX.md must link COCOA_COMPONENT_ROOT_PRIMITIVES.md (T-331)"
  exit 1
fi

PRIMITIVES_DOC="$ROOT/docs/architecture/COCOA_COMPONENT_ROOT_PRIMITIVES.md"
live_root="$(find "$COMPONENTS" -maxdepth 1 -name '*.swift' | wc -l | tr -d ' ')"
doc_root="$(awk '/^## Root primitives/,/^## Sibling/' "$INDEX" | rg -o 'Total: [0-9]+' | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_root" || "$live_root" != "$doc_root" ]]; then
  echo "Cocoa component root primitives out of date: $live_root file(s), index says ${doc_root:-?} (T-331)"
  exit 1
fi

while IFS= read -r swift_file; do
  base="$(basename "$swift_file" .swift)"
  if ! rg -qF "\`${base}\`" "$PRIMITIVES_DOC"; then
    echo "COCOA_COMPONENT_ROOT_PRIMITIVES.md must list \`${base}\` (T-331)"
    exit 1
  fi
done < <(find "$COMPONENTS" -maxdepth 1 -name '*.swift' | sort)

echo "Cocoa component index audit passed ($live_count domains, $live_root root primitives)."