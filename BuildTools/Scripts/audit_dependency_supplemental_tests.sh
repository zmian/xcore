#!/usr/bin/env bash
# DEPENDENCY_SUPPLEMENTAL_TESTS.md lists extra dependency tests on disk.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/DEPENDENCY_SUPPLEMENTAL_TESTS.md"

if [[ ! -f "$DOC" ]]; then
  echo "Missing DEPENDENCY_SUPPLEMENTAL_TESTS.md"
  exit 1
fi

if ! rg -q 'DEPENDENCY_CLIENT_TESTS' "$DOC"; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must link DEPENDENCY_CLIENT_TESTS.md"
  exit 1
fi

if ! rg 'EventsClientTests' "$DOC" | rg -q 'ADR 0002' || ! rg 'EventsClientTests' "$DOC" | rg -q 'not ADR 0004'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md EventsClientTests row must cite ADR 0002 vs 0004 (T-387)"
  exit 1
fi

errors=0
while IFS='|' read -r _ path _; do
  path="$(echo "$path" | tr -d '`' | sed 's/^ *//;s/ *$//')"
  [[ -z "$path" || "$path" == "File" ]] && continue
  [[ "$path" != Tests/* ]] && continue
  if [[ ! -f "$ROOT/$path" ]]; then
    echo "DEPENDENCY_SUPPLEMENTAL_TESTS: missing $path"
    errors=1
  fi
done < <(awk '/^\| `Tests/,/^## / { if ($0 ~ /^## / && $0 !~ /^## Enforcement/) exit; print }' "$DOC")

if [[ "$errors" -ne 0 ]]; then
  exit 1
fi

echo "Dependency supplemental tests SSOT passed."