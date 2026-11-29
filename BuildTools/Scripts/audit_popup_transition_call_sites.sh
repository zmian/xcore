#!/usr/bin/env bash
# Budgets TransitionStorage wiring for E-001 design spike (T-412).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/POPUP_COMPONENT.md"
SOURCES="$ROOT/Sources/Xcore"
popup_file="$SOURCES/SwiftUI/Components/Popup/Popup.swift"

expected_transition_storage=1

if [[ ! -f "$DOC" || ! -f "$popup_file" ]]; then
  echo "POPUP_COMPONENT.md or Popup.swift missing"
  exit 1
fi

for token in 'Call-site inventory' T-412; do
  if ! rg -q "$token" "$DOC"; then
    echo "POPUP_COMPONENT.md must document $token (T-412)"
    exit 1
  fi
done

if ! rg -q 'audit_popup_transition_call_sites' "$DOC"; then
  echo "POPUP_COMPONENT.md must reference audit_popup_transition_call_sites.sh"
  exit 1
fi

if ! rg -q 'struct TransitionStorage: @unchecked Sendable' "$popup_file"; then
  echo "TransitionStorage must remain @unchecked Sendable (E-001)"
  exit 1
fi

live_sites=0
while IFS= read -r file; do
  count="$(rg -c 'TransitionStorage\(' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_sites=$((live_sites + count))
done < <(rg -l 'TransitionStorage\(' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_sites" == "$expected_transition_storage" ]] || {
  echo "Expected $expected_transition_storage TransitionStorage( site(s) in Sources/Xcore; found $live_sites"
  exit 1
}

echo "Popup transition call-site audit passed ($live_sites site(s); E-001 spike)."