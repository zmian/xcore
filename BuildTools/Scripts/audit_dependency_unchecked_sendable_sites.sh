#!/usr/bin/env bash
# Budgets @unchecked Sendable sites under Swift/Dependencies (T-422).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"
DEPS="$ROOT/Sources/Xcore/Swift/Dependencies"

expected_sites=3

if [[ ! -f "$DOC" || ! -d "$DEPS" ]]; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md or Swift/Dependencies missing"
  exit 1
fi

for token in 'Site inventory' T-422 audit_dependency_unchecked_sendable_sites; do
  if ! rg -q "$token" "$DOC"; then
    echo "DEPENDENCY_UNCHECKED_SENDABLE.md must document $token"
    exit 1
  fi
done

required=(
  LiveAudioClient
  LivePushNotificationsCenterDelegate
  LiveAddressSearchCompleterDelegate
)

for symbol in "${required[@]}"; do
  if ! rg -q "$symbol" "$DOC"; then
    echo "DEPENDENCY_UNCHECKED_SENDABLE.md must list $symbol"
    exit 1
  fi
  if ! rg -q "$symbol" "$DEPS" --glob '*.swift'; then
    echo "Expected $symbol under Swift/Dependencies"
    exit 1
  fi
done

if rg -q '@unchecked Sendable' "$DEPS" --glob '*.swift' 2>/dev/null; then
  live_sites="$(rg -c '@unchecked Sendable' "$DEPS" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
else
  live_sites=0
fi

[[ "$live_sites" == "$expected_sites" ]] || {
  echo "Expected $expected_sites dependency @unchecked Sendable site(s); found $live_sites"
  exit 1
}

if ! rg -q '3\+5\+8' "$DOC" || ! rg -q 'T-439' "$DOC"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must cite package buckets T-439 3+5+8 (T-571)"
  exit 1
fi

echo "Dependency @unchecked Sendable site audit passed ($live_sites site(s); T-422)."