#!/usr/bin/env bash
# Ensures COCOA_EXTENSIONS_INDEX.md matches Cocoa/Extensions layout.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INDEX="$ROOT/docs/architecture/COCOA_EXTENSIONS_INDEX.md"
EXTENSIONS="$ROOT/Sources/Xcore/Cocoa/Extensions"

live_domains="$(find "$EXTENSIONS" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
live_root="$(find "$EXTENSIONS" -maxdepth 1 -name '*.swift' | wc -l | tr -d ' ')"
doc_domains="$(rg -o 'Total: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"
doc_root="$(rg -o 'Root files: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_domains" || -z "$doc_root" ]]; then
  echo "Could not read Total / Root files from COCOA_EXTENSIONS_INDEX.md"
  exit 1
fi

if [[ "$live_domains" != "$doc_domains" || "$live_root" != "$doc_root" ]]; then
  echo "Cocoa extensions index out of date: $live_domains folder(s), $live_root root file(s)"
  exit 1
fi

table_rows="$(rg '^\| `[^`]+` \|' "$INDEX" | wc -l | tr -d ' ')"
if [[ "$table_rows" != "$doc_domains" ]]; then
  echo "COCOA_EXTENSIONS_INDEX table has $table_rows rows, Total says $doc_domains"
  exit 1
fi

if ! rg -q 'EXTENSION_INDEXES' "$INDEX"; then
  echo "COCOA_EXTENSIONS_INDEX.md must link EXTENSION_INDEXES.md hub"
  exit 1
fi

if ! rg -q 'LAYER_IMPORTS' "$INDEX"; then
  echo "COCOA_EXTENSIONS_INDEX.md must link LAYER_IMPORTS.md"
  exit 1
fi

for ext_doc in COCOA_EXTENSIONS_SSOT_MESH UIFONT_EXTENSIONS COCOA_UIKIT_EXTENSIONS_ROUTING; do
  if ! rg -q "$ext_doc" "$INDEX"; then
    echo "COCOA_EXTENSIONS_INDEX.md must link ${ext_doc}.md (T-328)"
    exit 1
  fi
done

ROUTING="$ROOT/docs/architecture/COCOA_UIKIT_EXTENSIONS_ROUTING.md"
while IFS= read -r swift_file; do
  base="$(basename "$swift_file" .swift)"
  if ! rg -qF "\`${base}\`" "$ROUTING"; then
    echo "COCOA_UIKIT_EXTENSIONS_ROUTING.md must list \`${base}\` (T-328)"
    exit 1
  fi
done < <(find "$EXTENSIONS" -maxdepth 1 -name '*.swift' | sort)

echo "Cocoa extensions index audit passed ($live_domains folders, $live_root root files)."