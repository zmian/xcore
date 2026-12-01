#!/usr/bin/env bash
# Ensures EXTENSIONS_INDEX.md matches Swift/Extensions layout.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INDEX="$ROOT/docs/architecture/EXTENSIONS_INDEX.md"
EXTENSIONS="$ROOT/Sources/Xcore/Swift/Extensions"

live_domains="$(find "$EXTENSIONS" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
live_root="$(find "$EXTENSIONS" -maxdepth 1 -name '*.swift' | wc -l | tr -d ' ')"
doc_domains="$(rg -o 'Total: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"
doc_root="$(rg -o 'Root files: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_domains" || -z "$doc_root" ]]; then
  echo "Could not read Total / Root files from EXTENSIONS_INDEX.md"
  exit 1
fi

if [[ "$live_domains" != "$doc_domains" ]]; then
  echo "Extensions index out of date: $live_domains folder(s), index says $doc_domains"
  exit 1
fi

if [[ "$live_root" != "$doc_root" ]]; then
  echo "Extensions root file count out of date: $live_root file(s), index says $doc_root"
  exit 1
fi

table_rows="$(rg '^\| `[^`]+` \|' "$INDEX" | wc -l | tr -d ' ')"
if [[ "$table_rows" != "$doc_domains" ]]; then
  echo "EXTENSIONS_INDEX.md table has $table_rows rows, Total says $doc_domains"
  exit 1
fi

if ! rg -q 'EXTENSION_INDEXES' "$INDEX"; then
  echo "EXTENSIONS_INDEX.md must link EXTENSION_INDEXES.md hub"
  exit 1
fi

if ! rg -q 'FORMATTER_CODING_FORMAT_STYLE' "$INDEX"; then
  echo "EXTENSIONS_INDEX.md must link FORMATTER_CODING_FORMAT_STYLE.md (Codable / T-301)"
  exit 1
fi

for ext_doc in SWIFT_EXTENSIONS_SSOT_MESH NUMBERS_EXTENSIONS STRING_EXTENSIONS URL_EXTENSIONS SWIFT_ROOT_EXTENSIONS_ROUTING; do
  if ! rg -q "$ext_doc" "$INDEX"; then
    echo "EXTENSIONS_INDEX.md must link ${ext_doc}.md (T-329)"
    exit 1
  fi
done

ROUTING="$ROOT/docs/architecture/SWIFT_ROOT_EXTENSIONS_ROUTING.md"
while IFS= read -r swift_file; do
  base="$(basename "$swift_file" .swift)"
  if ! rg -qF "\`${base}\`" "$ROUTING"; then
    echo "SWIFT_ROOT_EXTENSIONS_ROUTING.md must list \`${base}\` (T-329)"
    exit 1
  fi
done < <(find "$EXTENSIONS" -maxdepth 1 -name '*.swift' | sort)

MESH="$ROOT/docs/architecture/SWIFT_EXTENSIONS_SSOT_MESH.md"
if ! rg -q 'FORMATTER_CODING_FORMAT_STYLE' "$MESH" || ! rg -q 'SWIFT_ROOT_EXTENSIONS_ROUTING' "$MESH"; then
  echo "SWIFT_EXTENSIONS_SSOT_MESH.md must link Codable and root routing (T-329)"
  exit 1
fi

echo "Extensions index audit passed ($live_domains domains, $live_root root files)."