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

SOURCES="$ROOT/Sources/Xcore"
POND_CODABLE_REL="Sources/Xcore/SwiftUI/Components/Pond/Pond+CodableStorage.swift"
POND_CODABLE="$ROOT/$POND_CODABLE_REL"
STRING_CONVERTER_REL="Sources/Xcore/Swift/Components/StringConverter.swift"

json_instantiation_sources() {
  rg -n 'JSON(En|De)coder\(\)' "$SOURCES" --glob '*.swift' 2>/dev/null || true
}

is_doc_comment_line() {
  local line="$1"
  local trimmed
  trimmed="$(printf '%s' "$line" | sed 's/^[[:space:]]*//')"
  [[ "$trimmed" == ///* ]]
}

while IFS= read -r match; do
  [[ -z "$match" ]] && continue
  file="${match%%:*}"
  rest="${match#*:}"
  text="${rest#*:}"
  if is_doc_comment_line "$text"; then
    continue
  fi
  rel="${file#"$ROOT/"}"
  if [[ "$rel" != "$POND_CODABLE_REL" ]]; then
    echo "JSONEncoder() only allowed in Pond+CodableStorage.swift (T-348); found in $rel"
    exit 1
  fi
done < <(json_instantiation_sources | rg 'JSONEncoder\(\)' || true)

while IFS= read -r match; do
  [[ -z "$match" ]] && continue
  file="${match%%:*}"
  rest="${match#*:}"
  text="${rest#*:}"
  if is_doc_comment_line "$text"; then
    continue
  fi
  rel="${file#"$ROOT/"}"
  case "$rel" in
    "$POND_CODABLE_REL") ;;
    "$STRING_CONVERTER_REL") ;;
    *)
      echo "JSONDecoder() only allowed in Pond+CodableStorage.swift and StringConverter.swift (T-348); found in $rel"
      exit 1
      ;;
  esac
done < <(json_instantiation_sources | rg 'JSONDecoder\(\)' || true)

if ! rg -q 'JSONEncoder\(\)' "$POND_CODABLE"; then
  echo "Pond+CodableStorage.swift must call JSONEncoder() for persistence encoding (T-348)"
  exit 1
fi

if ! rg -q 'JSON instantiation allowlist' "$DOC"; then
  echo "CODING_DEFAULTS.md must document JSON instantiation allowlist (T-348)"
  exit 1
fi

echo "Coding defaults audit passed (SSOT on CodingFormatStyleDefaults)."