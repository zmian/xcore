#!/usr/bin/env bash
# Associated-object key pattern (ADR 0006): UInt8 tokens; colocated cache statics only (T-658; **2** sites post **T-662**).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCES="$ROOT/Sources/Xcore"

allowlisted=(
  "Sources/Xcore/Swift/Components/DatesTimers/Date/Format/Date+LegacyFormatStyle.swift"
  "Sources/Xcore/Cocoa/Components/UIImage/ImageFetcher/ImageFetcher+Default.swift"
)

if rg -q 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  while IFS= read -r hit; do
    [[ -z "$hit" ]] && continue
    file="${hit%%:*}"
    rel="${file#"$ROOT"/}"
    allowed=0
    for path in "${allowlisted[@]}"; do
      if [[ "$rel" == "$path" ]]; then
        allowed=1
        break
      fi
    done
    if [[ "$allowed" -eq 0 ]]; then
      echo "Sources/Xcore must not use nonisolated(unsafe) outside colocated cache statics (T-658): $rel"
      rg -n 'nonisolated\(unsafe\)' "$file"
      exit 1
    fi
  done < <(rg -l 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

  unsafe_live="$(rg -c 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
  if [[ "$unsafe_live" -ne 2 ]]; then
    echo "Expected exactly 2 nonisolated(unsafe) colocated cache statics (T-662); found $unsafe_live"
    rg -n 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift'
    exit 1
  fi
fi

key_files=()
while IFS= read -r file; do
  [[ -n "$file" ]] && key_files+=("$file")
done < <(rg -l 'enum AssociatedKey' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

for file in "${key_files[@]}"; do
  if rg -q 'static var [A-Za-z0-9_]+ = "' "$file" 2>/dev/null; then
    echo "Associated object keys must use AssociatedObjectKey (static let), not String literals:"
    rg -n 'static var [A-Za-z0-9_]+ = "' "$file"
    exit 1
  fi
  if rg -q 'static var [A-Za-z0-9_]+: UInt8' "$file" 2>/dev/null; then
    echo "Associated object keys must use static let AssociatedObjectKey(), not mutable UInt8:"
    rg -n 'static var [A-Za-z0-9_]+: UInt8' "$file"
    exit 1
  fi
  if rg -q 'nonisolated\(unsafe\).*AssociatedKey|AssociatedKey.*nonisolated\(unsafe\)' "$file" 2>/dev/null; then
    echo "AssociatedKey enums must not use nonisolated(unsafe): $file"
    exit 1
  fi
done

echo "Associated object keys audit passed."