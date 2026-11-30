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

echo "Dependency per-key live SSOT index passed."