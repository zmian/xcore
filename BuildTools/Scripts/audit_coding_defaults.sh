#!/usr/bin/env bash
# Single SSOT for numeric JSON encode-as-string default (ADR entropy reduction).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/CODING_DEFAULTS.md"
FORMAT="$ROOT/Sources/Xcore/Swift/Extensions/Codable/FormatStyle"
DEFAULTS="$FORMAT/CodingFormatStyle+Defaults.swift"

if [[ ! -f "$DOC" ]]; then
  echo "Missing docs/architecture/CODING_DEFAULTS.md"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$DOC"; then
  echo "CODING_DEFAULTS.md must link LAYOUT_INDEXES.md (T-241)"
  exit 1
fi

if rg -q 'nonisolated\(unsafe\).*defaultEncodeAsString' "$FORMAT" --glob '*.swift' 2>/dev/null; then
  echo "defaultEncodeAsString must not use nonisolated(unsafe); use CodingFormatStyleDefaults + LockIsolated"
  rg -n 'defaultEncodeAsString' "$FORMAT" --glob '*.swift' || true
  exit 1
fi

if ! rg -q 'LockIsolated' "$DEFAULTS"; then
  echo "CodingFormatStyleDefaults must guard defaultEncodeAsString with LockIsolated"
  exit 1
fi

if ! rg -q 'enum CodingFormatStyleDefaults' "$DEFAULTS"; then
  echo "Missing CodingFormatStyleDefaults"
  exit 1
fi

for file in CodingFormatStyle+Decimal.swift CodingFormatStyle+Double.swift; do
  if rg -q 'nonisolated\(unsafe\).*defaultEncodeAsString' "$FORMAT/$file" 2>/dev/null; then
    echo "Duplicate unsafe defaultEncodeAsString in $file"
    exit 1
  fi
done

echo "Coding defaults audit passed (SSOT on CodingFormatStyleDefaults)."