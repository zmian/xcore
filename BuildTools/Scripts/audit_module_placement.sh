#!/usr/bin/env bash
# Enforces where DependencyKey types and dependency clients may live.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCES="$ROOT/Sources/Xcore"
ADR0003="$ROOT/docs/architecture/adr/0003-module-boundaries.md"

DEPENDENCY_KEY_ALLOWLIST=(
  "Sources/Xcore/SwiftUI/Components/Pond/Pond.swift"
)

UNIMPLEMENTED_STYLE_PATHS=(
  "$SOURCES/Swift/Dependencies"
  "$SOURCES/SwiftUI/Components/Pond"
)

failures=()

if [[ ! -f "$ADR0003" ]]; then
  failures+=("Missing docs/architecture/adr/0003-module-boundaries.md")
elif ! rg -q 'LAYOUT_INDEXES' "$ADR0003"; then
  failures+=("adr/0003-module-boundaries.md must link LAYOUT_INDEXES.md (T-243)")
fi

key_files=()
while IFS= read -r line; do
  key_files+=("$line")
done < <(rg --no-heading -l '^\s*(private\s+)?enum\s+\w+.*:\s*DependencyKey' "$SOURCES" || true)

for file in "${key_files[@]}"; do
  rel="${file#"$ROOT/"}"
  if [[ "$rel" == Sources/Xcore/Swift/Dependencies/* ]]; then
    continue
  fi
  allowed=false
  for path in "${DEPENDENCY_KEY_ALLOWLIST[@]}"; do
    if [[ "$rel" == "$path" ]]; then
      allowed=true
      break
    fi
  done
  if ! $allowed; then
    failures+=("DependencyKey outside Swift/Dependencies: $rel")
  fi
done

while IFS= read -r -d '' file; do
  rel="${file#"$ROOT/"}"
  if [[ "$rel" == Sources/Xcore/Swift/Dependencies/* ]]; then
    continue
  fi
  if [[ "$rel" == *Client*.swift ]] && grep -q 'extension DependencyValues' "$file"; then
    failures+=("Dependency client not under Swift/Dependencies: $rel")
  fi
done < <(find "$SOURCES" -name '*Client*.swift' -print0 2>/dev/null)

if rg -q 'IssueReporting\.' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  rg -n 'IssueReporting\.' "$SOURCES" --glob '*.swift' || true
  failures+=("Use reportIssue for unimplemented types (see ADR 0003)")
fi

for path in "${UNIMPLEMENTED_STYLE_PATHS[@]}"; do
  if rg -q 'reportIssue\("\$\(Self\.self\)' "$path" --glob '*.swift' 2>/dev/null; then
    rg -n 'reportIssue\("\$\(Self\.self\)' "$path" --glob '*.swift' || true
    failures+=('Use raw #\"Unimplemented: @Dependency(...)\"# strings (see ADR 0003)')
  fi
  if rg -q ' is unimplemented' "$path" --glob '*.swift' 2>/dev/null; then
    rg -n ' is unimplemented' "$path" --glob '*.swift' || true
    failures+=("Replace legacy unimplemented message wording (see ADR 0003)")
  fi
done

POND_DOC="$ROOT/docs/architecture/POND_STORAGE.md"
if [[ ! -f "$POND_DOC" ]]; then
  failures+=("Missing docs/architecture/POND_STORAGE.md")
elif ! rg -q 'audit_module_placement' "$POND_DOC"; then
  failures+=("POND_STORAGE.md must reference audit_module_placement.sh")
elif ! rg -q 'LAYOUT_INDEXES' "$POND_DOC"; then
  failures+=("POND_STORAGE.md must link LAYOUT_INDEXES.md (T-237)")
fi

POND_STORAGE_DOC="$ROOT/docs/architecture/SESSION_COUNTER_POND_STORAGE.md"
if [[ ! -f "$POND_STORAGE_DOC" ]]; then
  failures+=("Missing docs/architecture/SESSION_COUNTER_POND_STORAGE.md")
elif ! rg -q 'SessionCounterPondStorage' "$POND_STORAGE_DOC"; then
  failures+=("SESSION_COUNTER_POND_STORAGE.md must document SessionCounterPondStorage")
elif ! rg -q 'audit_module_placement' "$POND_STORAGE_DOC"; then
  failures+=("SESSION_COUNTER_POND_STORAGE.md must reference audit_module_placement.sh")
fi

SESSION_COUNTER_LIVE="$ROOT/Sources/Xcore/Swift/Dependencies/SessionCounter/SessionCounterClient+Live.swift"
SESSION_COUNTER_LIVE_ENGINE="$ROOT/Sources/Xcore/Swift/Dependencies/SessionCounter/SessionCounterClient+LiveEngine.swift"
SESSION_COUNTER_STORAGE="$ROOT/Sources/Xcore/Swift/Dependencies/SessionCounter/SessionCounterPondStorage.swift"
if [[ ! -f "$SESSION_COUNTER_STORAGE" ]]; then
  failures+=("Missing SessionCounterPondStorage.swift (canonical session count Pond key)")
elif [[ ! -f "$SESSION_COUNTER_LIVE_ENGINE" ]] || ! rg -q 'SessionCounterPondStorage' "$SESSION_COUNTER_LIVE_ENGINE"; then
  failures+=("SessionCounterClient+LiveEngine must delegate Pond storage to SessionCounterPondStorage")
elif rg -q 'extension Pond' "$SESSION_COUNTER_LIVE"; then
  failures+=("SessionCounterClient+Live must not extend Pond (use SessionCounterPondStorage)")
elif rg -q 'func requestReviewIfNeeded' "$SESSION_COUNTER_LIVE"; then
  failures+=("SessionCounterClient+Live must not define requestReviewIfNeeded (T-502)")
elif ! rg -q 'func requestReviewIfNeeded' "$SESSION_COUNTER_STORAGE"; then
  failures+=("SessionCounterPondStorage must define requestReviewIfNeeded (T-502)")
elif ! rg -q 'incrementAndRequestReviewIfNeeded' "$SESSION_COUNTER_STORAGE"; then
  failures+=("SessionCounterPondStorage must define incrementAndRequestReviewIfNeeded (T-520)")
elif ! rg -q 'incrementAndRequestReviewIfNeeded' "$SESSION_COUNTER_LIVE_ENGINE"; then
  failures+=("SessionCounterClient+LiveEngine must call incrementAndRequestReviewIfNeeded (T-520)")
elif rg -q 'SessionCounterPondStorage\.increment\(in: pond\)' "$SESSION_COUNTER_LIVE_ENGINE"; then
  failures+=("SessionCounterClient+LiveEngine must not call increment without incrementAndRequestReviewIfNeeded (T-520)")
elif rg -q 'struct LiveSessionCounterClient' "$SESSION_COUNTER_LIVE"; then
  failures+=("LiveSessionCounterClient must be in SessionCounterClient+LiveEngine.swift (T-612)")
fi

SESSION_COUNTER_TEST="$ROOT/Tests/XcoreTests/Clients/SessionCounterPondStorageTests.swift"
if [[ ! -f "$SESSION_COUNTER_TEST" ]]; then
  failures+=("Missing SessionCounterPondStorageTests.swift (canonical Pond storage behavior)")
elif ! rg -q 'SessionCounterPondStorage' "$SESSION_COUNTER_TEST"; then
  failures+=("SessionCounterPondStorageTests must exercise SessionCounterPondStorage")
elif ! rg -q 'requestReviewIfNeeded' "$SESSION_COUNTER_TEST"; then
  failures+=("SessionCounterPondStorageTests must exercise requestReviewIfNeeded (T-504)")
elif ! rg -q 'requestReviewSkipsWhenSessionCountNotOnVisitMultiple' "$SESSION_COUNTER_TEST"; then
  failures+=("SessionCounterPondStorageTests must cover non-multiple visit gating (T-517)")
elif ! rg -q 'FeatureFlag\.setValue' "$SESSION_COUNTER_TEST"; then
  failures+=("SessionCounterPondStorageTests must configure visit multiple via FeatureFlag.setValue (T-507)")
elif ! rg -q 'incrementAndRequestReviewIfNeeded' "$SESSION_COUNTER_TEST"; then
  failures+=("SessionCounterPondStorageTests must exercise incrementAndRequestReviewIfNeeded (T-521)")
elif ! rg -q '@Suite\(\.serialized\)' "$SESSION_COUNTER_TEST"; then
  failures+=("SessionCounterPondStorageTests must use @Suite(.serialized) for FeatureFlag isolation (T-523)")
fi

if ((${#failures[@]} > 0)); then
  echo "Module placement audit failed:"
  printf '  - %s\n' "${failures[@]}"
  echo "See docs/architecture/adr/0003-module-boundaries.md"
  exit 1
fi

echo "Module placement audit passed."