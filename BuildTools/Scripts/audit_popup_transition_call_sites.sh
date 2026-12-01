#!/usr/bin/env bash
# Budgets Popup.Transition SSOT for E-001 closure (T-412 / T-639).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/POPUP_COMPONENT.md"
SOURCES="$ROOT/Sources/Xcore"
popup_file="$SOURCES/SwiftUI/Components/Popup/Popup.swift"

if [[ ! -f "$DOC" || ! -f "$popup_file" ]]; then
  echo "POPUP_COMPONENT.md or Popup.swift missing"
  exit 1
fi

for token in 'Call-site inventory' T-412 T-639; do
  if ! rg -q "$token" "$DOC"; then
    echo "POPUP_COMPONENT.md must document $token (T-639)"
    exit 1
  fi
done

if ! rg -q 'audit_popup_transition_call_sites' "$DOC"; then
  echo "POPUP_COMPONENT.md must reference audit_popup_transition_call_sites.sh"
  exit 1
fi

if rg -q 'TransitionStorage' "$popup_file"; then
  echo "Popup must not use TransitionStorage after E-001 T-639 (POPUP_COMPONENT.md)"
  exit 1
fi

if ! rg -q 'enum Transition: Hashable, Sendable' "$popup_file"; then
  echo "Popup must define Sendable Popup.Transition (T-639)"
  exit 1
fi

if rg -q '@unchecked Sendable' "$popup_file"; then
  echo "Popup.swift must have no @unchecked Sendable after T-639"
  exit 1
fi

live_sites=0
while IFS= read -r file; do
  count="$(rg -c '\.anyTransition' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_sites=$((live_sites + count))
done < <(rg -l '\.anyTransition' "$SOURCES/SwiftUI/Components/Popup" --glob '*.swift' 2>/dev/null || true)

[[ "$live_sites" -ge 1 ]] || {
  echo "Expected at least 1 anyTransition use in Popup/; found $live_sites"
  exit 1
}

METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
doc_unchecked="$(awk -F'|' 'index($2, "@unchecked Sendable in Sources/Xcore") > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS")"
next_unchecked=$((doc_unchecked - 1))
if ! rg -qF "**${doc_unchecked}→${next_unchecked}**" "$DOC"; then
  echo "POPUP_COMPONENT.md must cite reduction budget ${doc_unchecked}→${next_unchecked} (T-649)"
  exit 1
fi

echo "Popup transition call-site audit passed ($live_sites anyTransition site(s); E-001 T-639)."