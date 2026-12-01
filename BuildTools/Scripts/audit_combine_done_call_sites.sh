#!/usr/bin/env bash
# Budgets Publisher.done(_:) usage for E-006 design spike (T-408).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/COMBINE_COMPONENT.md"
SOURCES="$ROOT/Sources/Xcore"
publisher_file="$SOURCES/Swift/Components/Combine/Publisher+Extensions.swift"

expected_production=0

if [[ ! -f "$DOC" || ! -f "$publisher_file" ]]; then
  echo "COMBINE_COMPONENT.md or Publisher+Extensions.swift missing"
  exit 1
fi

for token in 'Call-site inventory' T-408; do
  if ! rg -q "$token" "$DOC"; then
    echo "COMBINE_COMPONENT.md must document $token (T-408)"
    exit 1
  fi
done

if ! rg -q 'audit_combine_done_call_sites' "$DOC"; then
  echo "COMBINE_COMPONENT.md must reference audit_combine_done_call_sites.sh"
  exit 1
fi

if rg -q 'DoneSubscriberCancellables' "$publisher_file"; then
  echo "Publisher.done must not use global DoneSubscriberCancellables (T-633)"
  exit 1
fi

if ! rg -q 'DoneSubscriptionLifetime' "$publisher_file"; then
  echo "Publisher.done must use DoneSubscriptionLifetime (T-633)"
  exit 1
fi

if rg -q '@unchecked Sendable' "$publisher_file"; then
  echo "Publisher+Extensions must have no @unchecked Sendable (T-633)"
  exit 1
fi

live_production=0
while IFS= read -r file; do
  [[ "$file" == *"/Swift/Components/Combine/"* ]] && continue
  count="$(rg -c '\.done\s*\{' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_production=$((live_production + count))
done < <(rg -l '\.done\s*\{' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_production" == "$expected_production" ]] || {
  echo "Expected $expected_production Publisher.done { … } site(s) outside Combine/; found $live_production"
  exit 1
}

METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
doc_unchecked="$(awk -F'|' 'index($2, "@unchecked Sendable in Sources/Xcore") > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS")"
next_unchecked=$((doc_unchecked - 1))
arrow="**${doc_unchecked}→${next_unchecked}**"
if ! rg -qF "budget ${arrow}" "$DOC"; then
  echo "COMBINE_COMPONENT.md must cite reduction budget ${doc_unchecked}→${next_unchecked} (T-561)"
  exit 1
fi
if rg -q '18→17' "$DOC"; then
  echo "COMBINE_COMPONENT.md must not cite stale budget 18→17 (T-561)"
  exit 1
fi

echo "Combine done call-site audit passed ($live_production production site(s); E-006 spike)."