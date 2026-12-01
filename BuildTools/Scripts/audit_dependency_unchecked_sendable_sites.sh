#!/usr/bin/env bash
# Budgets @unchecked Sendable sites under Swift/Dependencies (T-422).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"
DEPS="$ROOT/Sources/Xcore/Swift/Dependencies"

expected_sites=1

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
  LivePushNotificationsCenterDelegate
)

if ! rg -q 'final class LiveAudioClient: Sendable' "$DEPS" --glob '*AudioPlayerClient+LiveEngine.swift'; then
  echo "LiveAudioClient must be plain Sendable in AudioPlayerClient+LiveEngine.swift (T-627)"
  exit 1
fi

if rg -q 'LiveAudioClient: @unchecked Sendable' "$DEPS" --glob '*.swift' 2>/dev/null; then
  echo "LiveAudioClient must not use @unchecked Sendable (T-627)"
  exit 1
fi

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

if ! rg -q '1\+5\+1' "$DOC" || ! rg -q 'T-439' "$DOC"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must cite package buckets T-439 1\+5\+1 (T-664)"
  exit 1
fi

ARCH_ROOT="$ROOT/docs/architecture"
per_key_site_docs=(
  "AUDIO_PLAYER_CLIENT.md:LiveAudioClient"
  "PUSH_NOTIFICATIONS_CLIENT.md:LivePushNotificationsCenterDelegate"
)

for entry in "${per_key_site_docs[@]}"; do
  file="${entry%%:*}"
  symbol="${entry##*:}"
  path="$ARCH_ROOT/$file"
  if [[ ! -f "$path" ]]; then
    echo "Missing $file for per-key site mesh (T-578)"
    exit 1
  fi
  for token in T-422 audit_dependency_unchecked_sendable_sites "$symbol"; do
    if ! rg -q "$token" "$path"; then
      echo "$file must document $token for dependency site inventory mesh (T-578)"
      exit 1
    fi
  done
  if rg -q '\*\*3\*\* dependency' "$path"; then
    echo "$file must not cite stale 3 dependency @unchecked sites (T-631)"
    exit 1
  fi
done

address_ssot="$ARCH_ROOT/ADDRESS_SEARCH_CLIENT.md"
if [[ ! -f "$address_ssot" ]]; then
  echo "Missing ADDRESS_SEARCH_CLIENT.md for T-664 delegate mesh"
  exit 1
fi
for token in T-664 AddressSearchCompleterSessions LiveAddressSearchCompleterDelegate; do
  if ! rg -q "$token" "$address_ssot"; then
    echo "ADDRESS_SEARCH_CLIENT.md must document $token (T-664)"
    exit 1
  fi
done
if rg -q '§ `@unchecked` site' "$address_ssot"; then
  echo "ADDRESS_SEARCH_CLIENT.md must not cite stale @unchecked site after T-664"
  exit 1
fi

echo "Dependency @unchecked Sendable site audit passed ($live_sites site(s); T-422)."