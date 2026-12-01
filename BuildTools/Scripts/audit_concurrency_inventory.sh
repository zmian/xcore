#!/usr/bin/env bash
# Ensures CONCURRENCY_INVENTORY.md stays in sync with nonisolated(unsafe) usage count.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INVENTORY="$ROOT/docs/architecture/CONCURRENCY_INVENTORY.md"
SOURCES="$ROOT/Sources/Xcore"

if rg -q 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  live_count="$(rg -c 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
else
  live_count=0
fi
doc_count="$(rg -o 'Total: [0-9]+' "$INVENTORY" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_count" ]]; then
  echo "Could not read total from CONCURRENCY_INVENTORY.md"
  exit 1
fi

if [[ "$live_count" != "$doc_count" ]]; then
  echo "Concurrency inventory out of date: found $live_count nonisolated(unsafe), doc says $doc_count"
  echo "Update docs/architecture/CONCURRENCY_INVENTORY.md"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$INVENTORY"; then
  echo "CONCURRENCY_INVENTORY.md must link LAYOUT_INDEXES.md (T-242)"
  exit 1
fi

if ! rg -q '\*\*8\*\* = \*\*1\+5\+1\*\*' "$INVENTORY" || ! rg -q 'T-439' "$INVENTORY"; then
  echo "CONCURRENCY_INVENTORY.md must cite @unchecked Sendable budget 7 (T-439 2+5+1) (T-660)"
  exit 1
fi

if rg -q '\*\*14\*\* = \*\*2\+5\+3\*\*' "$INVENTORY"; then
  echo "CONCURRENCY_INVENTORY.md must not cite stale Sendable budget 14 (T-646)"
  exit 1
fi

echo "Concurrency inventory audit passed ($live_count annotations)."