#!/usr/bin/env bash
# Budgets UserDefaultsPond construction for E-002 design spike (T-415).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/POND_STORAGE.md"
SOURCES="$ROOT/Sources/Xcore"
definition="$SOURCES/SwiftUI/Components/Pond/Variants/Pond+UserDefaults.swift"

expected_production=1

if [[ ! -f "$DOC" || ! -f "$definition" ]]; then
  echo "POND_STORAGE.md or Pond+UserDefaults.swift missing"
  exit 1
fi

for token in 'Call-site inventory' T-415 T-641; do
  if ! rg -q "$token" "$DOC"; then
    echo "POND_STORAGE.md must document $token (T-415)"
    exit 1
  fi
done

if ! rg -q 'audit_pond_userdefaults_call_sites' "$DOC"; then
  echo "POND_STORAGE.md must reference audit_pond_userdefaults_call_sites.sh"
  exit 1
fi

if rg -q '@unchecked Sendable' "$definition"; then
  echo "UserDefaultsPond must not use @unchecked Sendable (E-002 closed T-641)"
  exit 1
fi

if ! rg -q 'struct UserDefaultsPond: Pond, Sendable' "$definition"; then
  echo "UserDefaultsPond must be plain Sendable (T-641)"
  exit 1
fi

if ! rg -q 'suiteName' "$definition"; then
  echo "UserDefaultsPond must use suiteName backend (T-641)"
  exit 1
fi

live_production=0
while IFS= read -r file; do
  [[ "$file" == "$definition" ]] && continue
  count="$(rg -c 'UserDefaultsPond\(' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_production=$((live_production + count))
done < <(rg -l 'UserDefaultsPond\(' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_production" == "$expected_production" ]] || {
  echo "Expected $expected_production UserDefaultsPond( site(s) outside definition; found $live_production"
  exit 1
}

if ! rg -q -F 'Pond+Composite.swift' "$DOC"; then
  echo "POND_STORAGE.md must list Pond+Composite.swift"
  exit 1
fi

METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
doc_unchecked="$(awk -F'|' 'index($2, "@unchecked Sendable in Sources/Xcore") > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS")"
next_unchecked=$((doc_unchecked - 1))
if ! rg -qF "**${doc_unchecked}→${next_unchecked}**" "$DOC"; then
  echo "POND_STORAGE.md must cite reduction budget ${doc_unchecked}→${next_unchecked} (T-649)"
  exit 1
fi

if ! rg -q 'E-002b' "$DOC" || ! rg -q 'T-643' "$DOC"; then
  echo "POND_STORAGE.md must document E-002b closed T-643 (T-649)"
  exit 1
fi

echo "Pond UserDefaults call-site audit passed ($live_production production site(s); E-002 spike)."