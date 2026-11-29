#!/usr/bin/env bash
# DEPENDENCY_CLIENT_TESTS.md matches registry keys and on-disk test paths.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/DEPENDENCY_CLIENT_TESTS.md"
REGISTRY="$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"

doc_total="$(rg -o 'Total: [0-9]+' "$DOC" | head -1 | rg -o '[0-9]+' || true)"
registry_total="$(rg -o 'Total: [0-9]+' "$REGISTRY" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_total" || -z "$registry_total" ]]; then
  echo "Could not read Total from DEPENDENCY_CLIENT_TESTS.md or DEPENDENCY_REGISTRY.md"
  exit 1
fi

if [[ "$doc_total" != "$registry_total" ]]; then
  echo "DEPENDENCY_CLIENT_TESTS Total: $doc_total, DEPENDENCY_REGISTRY Total: $registry_total"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$DOC" || ! rg -q 'ADR 0002' "$DOC" || ! rg -q 'not ADR 0004' "$DOC"; then
  echo "DEPENDENCY_CLIENT_TESTS.md must distinguish EventsClient from ADR 0004 (T-387)"
  exit 1
fi

table_rows=0
errors=0

while IFS='|' read -r _ key path notes _; do
  key="$(echo "$key" | sed 's/^ *`//;s/` *$//;s/^ *//;s/ *$//')"
  [[ -z "$key" || "$key" == "Key" ]] && continue
  table_rows=$((table_rows + 1))

  path="$(echo "$path" | tr -d '`' | sed 's/^ *//;s/ *$//')"
  notes="$(echo "$notes" | sed 's/^ *//;s/ *$//')"

  if [[ "$path" == "—" || "$path" == "-" ]]; then
    echo "DEPENDENCY_CLIENT_TESTS: '\`$key\`' must list at least one test file"
    errors=1
    continue
  fi

  IFS=';' read -ra files <<< "$path"
  for rel in "${files[@]}"; do
    rel="$(echo "$rel" | sed 's/^ *//;s/ *$//')"
    if [[ ! -f "$ROOT/$rel" ]]; then
      echo "DEPENDENCY_CLIENT_TESTS: missing test file for '\`$key\`': $rel"
      errors=1
    fi
  done
done < <(awk '/^\| `[^`]+` \|/,/^## / { if ($0 ~ /^## / && $0 !~ /^## Adding/) exit; print }' "$DOC")

if [[ "$table_rows" -ne "$doc_total" ]]; then
  echo "DEPENDENCY_CLIENT_TESTS table rows: $table_rows, header says $doc_total"
  exit 1
fi

if [[ "$errors" -ne 0 ]]; then
  exit 1
fi

backlog_rows="$(rg -c '\*\*Backlog:\*\*' "$DOC" 2>/dev/null || true)"
backlog_rows="${backlog_rows:-0}"
if [[ "$backlog_rows" -ne 0 ]]; then
  echo "DEPENDENCY_CLIENT_TESTS still lists $backlog_rows Backlog row(s)"
  exit 1
fi

exempt_rows="$(rg -c '\*\*Exempt:\*\*' "$DOC" 2>/dev/null || true)"
exempt_rows="${exempt_rows:-0}"
if [[ "$exempt_rows" -ne 0 ]]; then
  echo "DEPENDENCY_CLIENT_TESTS still lists $exempt_rows Exempt row(s)"
  exit 1
fi

echo "Dependency client tests SSOT passed ($table_rows keys)."