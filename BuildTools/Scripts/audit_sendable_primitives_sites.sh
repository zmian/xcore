#!/usr/bin/env bash
# Budgets conditional @unchecked Sendable primitive sites (T-425).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/SENDABLE_PRIMITIVES.md"
SOURCES="$ROOT/Sources/Xcore"

expected_sites=5

primitive_files=(
  "$SOURCES/Swift/Components/ReferenceBox.swift"
  "$SOURCES/Swift/Components/Weak.swift"
  "$SOURCES/Swift/Components/Combine/ValuePublisher.swift"
  "$SOURCES/Cocoa/Protocols/ExtensibleByAssociatedObject.swift"
)

if [[ ! -f "$DOC" ]]; then
  echo "SENDABLE_PRIMITIVES.md missing"
  exit 1
fi

for path in "${primitive_files[@]}"; do
  if [[ ! -f "$path" ]]; then
    echo "Missing primitive file: $path"
    exit 1
  fi
done

for token in 'Site inventory' T-425 audit_sendable_primitives_sites; do
  if ! rg -q "$token" "$DOC"; then
    echo "SENDABLE_PRIMITIVES.md must document $token"
    exit 1
  fi
done

for symbol in ReferenceBox MutableReferenceBox Weak ValuePublisher AssociatedObjectKey; do
  if ! rg -q "$symbol" "$DOC"; then
    echo "SENDABLE_PRIMITIVES.md must list $symbol"
    exit 1
  fi
done

live_sites=0
for path in "${primitive_files[@]}"; do
  count="$(rg -c '@unchecked Sendable' "$path" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_sites=$((live_sites + count))
done

[[ "$live_sites" == "$expected_sites" ]] || {
  echo "Expected $expected_sites primitive @unchecked Sendable site(s); found $live_sites"
  exit 1
}

if ! rg -q '2\+5\+2' "$DOC" || ! rg -q 'T-439' "$DOC"; then
  echo "SENDABLE_PRIMITIVES.md must cite package buckets T-439 2\+5\+2 (T-658)"
  exit 1
fi

echo "Sendable primitives site audit passed ($live_sites site(s); T-425)."