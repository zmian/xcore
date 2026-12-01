#!/usr/bin/env bash
# DEPENDENCY_PER_KEY_LIVE_SSOT.md lists every subfolder +Live per-key doc.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/DEPENDENCY_PER_KEY_LIVE_SSOT.md"
REGISTRY="$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"
LAYOUT="$ROOT/docs/architecture/LAYOUT_INDEXES.md"
CATALOG="$ROOT/docs/architecture/REGISTRY_CATALOG.md"

if [[ ! -f "$DOC" ]]; then
  echo "Missing DEPENDENCY_PER_KEY_LIVE_SSOT.md"
  exit 1
fi

required_docs=(
  ADDRESS_SEARCH_CLIENT.md
  AUDIO_PLAYER_CLIENT.md
  HAPTIC_FEEDBACK_CLIENT.md
  PUSH_NOTIFICATIONS_CLIENT.md
  REQUEST_REVIEW_CLIENT.md
  SESSION_COUNTER_CLIENT.md
  SESSION_COUNTER_POND_STORAGE.md
)

for name in "${required_docs[@]}"; do
  if ! rg -q "$name" "$DOC"; then
    echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must reference $name"
    exit 1
  fi
done

if ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link DEPENDENCY_PER_KEY_LIVE_SSOT.md (T-513)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$LAYOUT"; then
  echo "LAYOUT_INDEXES.md must link DEPENDENCY_PER_KEY_LIVE_SSOT.md (T-513)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must list DEPENDENCY_PER_KEY_LIVE_SSOT.md (T-513)"
  exit 1
fi

POND_SESSION_DOC="$ROOT/docs/architecture/SESSION_COUNTER_POND_STORAGE.md"
if ! rg -q 'incrementAndRequestReviewIfNeeded' "$POND_SESSION_DOC"; then
  echo "SESSION_COUNTER_POND_STORAGE.md must document incrementAndRequestReviewIfNeeded (T-520)"
  exit 1
fi

SESSION_COUNTER_LIVE_ENGINE="$ROOT/Sources/Xcore/Swift/Dependencies/SessionCounter/SessionCounterClient+LiveEngine.swift"
if rg -q 'SessionCounterPondStorage\.increment\(in: pond\)' "$SESSION_COUNTER_LIVE_ENGINE"; then
  echo "SessionCounterClient+LiveEngine must use incrementAndRequestReviewIfNeeded, not separate increment (T-520)"
  exit 1
fi

if ! rg -q 'incrementAndRequestReviewIfNeeded' "$SESSION_COUNTER_LIVE_ENGINE"; then
  echo "SessionCounterClient+LiveEngine must call SessionCounterPondStorage.incrementAndRequestReviewIfNeeded (T-520)"
  exit 1
fi

if ! rg -q 'T-521' "$DOC" || ! rg -q 'T-523' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must cite T-521 and T-523 on sessionCounter row (T-527)"
  exit 1
fi

if ! rg -q 'T-422' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must cite T-422 on @unchecked delegate keys (T-578)"
  exit 1
fi

if ! rg -q 'T-627' "$DOC" || ! rg -q 'plain .Sendable. engine' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must document audioPlayer plain Sendable T-627 (T-630)"
  exit 1
fi

if rg -q 'audioPlayer.*@unchecked' "$DOC"; then
  echo "audioPlayer row must not cite @unchecked after T-627 (T-630)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$DOC" || ! rg -q 'T-597' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must document +LiveDelegate T-597 (T-602)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must link push host integration SSOT (T-687)"
  exit 1
fi

PUSH_DOC="$ROOT/docs/architecture/PUSH_NOTIFICATIONS_CLIENT.md"
if ! rg -q 'T-717' "$DOC" || ! rg -q 'P-004' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must cite push P-004 closure T-717"
  exit 1
fi
if ! rg -q 'T-717' "$PUSH_DOC" || ! rg -q 'PushNotificationCenterRouting' "$PUSH_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document P-004 closure T-717"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must link address observe migration SSOT (T-687)"
  exit 1
fi

ADDRESS_DOC="$ROOT/docs/architecture/ADDRESS_SEARCH_CLIENT.md"
if ! rg -q 'T-702' "$DOC" || ! rg -qF 'from(completions:' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT.md must cite address from(completions:) T-702 (T-704)"
  exit 1
fi
if ! rg -q 'T-702' "$ADDRESS_DOC" || ! rg -qF 'from(completions:' "$ADDRESS_DOC"; then
  echo "ADDRESS_SEARCH_CLIENT.md must document T-702 (T-704)"
  exit 1
fi

if ! rg -q 'T-733' "$DOC" || ! rg -q 'T-734' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT must cite P-005 prep T-733/T-734 (T-736)"
  exit 1
fi
if ! rg -q 'T-737' "$DOC" || ! rg -q 'addressSearchRequest' "$DOC"; then
  echo "DEPENDENCY_PER_KEY_LIVE_SSOT must cite P-005 prep T-737 addressSearchRequest (T-739)"
  exit 1
fi

if ! rg -qF '@Suite(.serialized)' "$POND_SESSION_DOC"; then
  echo "SESSION_COUNTER_POND_STORAGE.md must document @Suite(.serialized) (T-523)"
  exit 1
fi

echo "Dependency per-key live SSOT index passed."