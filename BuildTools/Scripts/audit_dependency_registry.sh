#!/usr/bin/env bash
# Ensures DEPENDENCY_REGISTRY.md matches live DependencyKey count in Sources/Xcore.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
REGISTRY="$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"
SOURCES="$ROOT/Sources/Xcore"

live_count="$(rg --no-heading -l '^\s*(private\s+)?enum\s+\w+.*:\s*DependencyKey' "$SOURCES" | wc -l | tr -d ' ')"
doc_count="$(rg -o 'Total: [0-9]+' "$REGISTRY" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_count" ]]; then
  echo "Could not read Total from DEPENDENCY_REGISTRY.md"
  exit 1
fi

if [[ "$live_count" != "$doc_count" ]]; then
  echo "Dependency registry out of date: $live_count DependencyKey file(s), registry says $doc_count"
  echo "Update docs/architecture/DEPENDENCY_REGISTRY.md"
  exit 1
fi

production_table="$(
  awk '/^\| Key \| Type \| Location \|$/,/^## / { if ($0 ~ /^## / && $0 !~ /^## Key default/) exit; print }' "$REGISTRY"
)"

missing=0
while IFS= read -r key; do
  [[ -z "$key" ]] && continue
  if ! rg -q "var ${key}:" "$SOURCES" --glob '*.swift'; then
    echo "DEPENDENCY_REGISTRY lists '\`${key}\`' but no DependencyValues property found"
    missing=1
  fi
done < <(printf '%s\n' "$production_table" | rg '^\| `[^`]+` \|' | sed -n 's/^| `\([^`]*\)`.*/\1/p')

if [[ "$missing" -ne 0 ]]; then
  exit 1
fi

path_errors=0
while IFS= read -r rel; do
  [[ -z "$rel" ]] && continue
  rel="${rel//\`/}"
  rel="${rel%% (*}"
  rel="${rel// /}"
  dir="$ROOT/Sources/Xcore/$rel"
  if [[ ! -d "$dir" ]]; then
    echo "DEPENDENCY_REGISTRY location missing on disk: Sources/Xcore/$rel"
    path_errors=1
  fi
done < <(printf '%s\n' "$production_table" | rg '^\| `[^`]+` \|' | awk -F'|' '{gsub(/^ +| +$/, "", $4); print $4}')

if [[ "$path_errors" -ne 0 ]]; then
  exit 1
fi

if ! rg -q 'SessionCounterPondStorage' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must document SessionCounterPondStorage for sessionCounter (T-170)"
  exit 1
fi

if ! rg -q 'ROOT_DEPENDENCY_CLIENTS' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link ROOT_DEPENDENCY_CLIENTS.md (T-214)"
  exit 1
fi

if ! rg -q 'HOST_WIRED_DEPENDENCY_CLIENTS' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link HOST_WIRED_DEPENDENCY_CLIENTS.md (T-214)"
  exit 1
fi

if ! rg -q 'VARIANT_SPLIT_CLIENTS' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link VARIANT_SPLIT_CLIENTS.md (T-217)"
  exit 1
fi

if ! rg -q 'LEGACY_DEPENDENCY_FOLDER_SUFFIX' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link LEGACY_DEPENDENCY_FOLDER_SUFFIX.md (T-219)"
  exit 1
fi

if ! rg -q 'LiveEngine' "$REGISTRY" || ! rg -q 'T-611' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY live wiring table must document +LiveEngine T-611 (T-621)"
  exit 1
fi

if ! rg -q 'SESSION_COUNTER_POND_STORAGE' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link SESSION_COUNTER_POND_STORAGE.md (T-220)"
  exit 1
fi

if ! rg -q 'POND_STORAGE' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link POND_STORAGE.md (T-222)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATIONS_CLIENT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link PUSH_NOTIFICATIONS_CLIENT in layout sub-SSOT (T-277)"
  exit 1
fi

if ! rg -q 'AUDIO_PLAYER_CLIENT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link AUDIO_PLAYER_CLIENT in layout sub-SSOT (T-280)"
  exit 1
fi

if ! rg -q 'SESSION_COUNTER_CLIENT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link SESSION_COUNTER_CLIENT in layout sub-SSOT (T-281)"
  exit 1
fi

if ! rg -q 'REQUEST_REVIEW_CLIENT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link REQUEST_REVIEW_CLIENT in layout sub-SSOT (T-506)"
  exit 1
fi

if ! rg -q 'HAPTIC_FEEDBACK_CLIENT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link HAPTIC_FEEDBACK_CLIENT in layout sub-SSOT (T-511)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link DEPENDENCY_PER_KEY_LIVE_SSOT (T-513)"
  exit 1
fi

if ! rg -q 'STATELESS_LIVE_DEPENDENCY_CLIENTS' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link STATELESS_LIVE_DEPENDENCY_CLIENTS (T-282)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_CLIENT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link ADDRESS_SEARCH_CLIENT in layout sub-SSOT (T-223)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LAYOUT' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link DEPENDENCY_LAYOUT.md for live wiring (T-179)"
  exit 1
fi

if ! rg -q 'Host-wired' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must document host-wired keys (T-179)"
  exit 1
fi

for key in appMonitoring appStatus; do
  if ! rg -q "\`${key}\`.*\.unimplemented" "$REGISTRY"; then
    echo "DEPENDENCY_REGISTRY live wiring table must mark \`${key}\` as .unimplemented host-wired"
    exit 1
  fi
done

if ! rg -q 'pushNotifications.*\+Noop|VARIANT_SPLIT|T-185' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY live wiring must document pushNotifications variant split (T-186)"
  exit 1
fi

if ! rg -q 'audit_dependency_unchecked_sendable_sites' "$REGISTRY" || ! rg -q 'T-422' "$REGISTRY"; then
  echo "DEPENDENCY_REGISTRY must cite dependency Sendable site audit (T-434)"
  exit 1
fi

echo "Dependency registry audit passed ($live_count production keys)."