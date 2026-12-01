#!/usr/bin/env bash
# DEPENDENCY_SUPPLEMENTAL_TESTS.md lists extra dependency tests on disk.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/DEPENDENCY_SUPPLEMENTAL_TESTS.md"

if [[ ! -f "$DOC" ]]; then
  echo "Missing DEPENDENCY_SUPPLEMENTAL_TESTS.md"
  exit 1
fi

if ! rg -q 'DEPENDENCY_CLIENT_TESTS' "$DOC"; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must link DEPENDENCY_CLIENT_TESTS.md"
  exit 1
fi

if ! rg 'EventsClientTests' "$DOC" | rg -q 'ADR 0002' || ! rg 'EventsClientTests' "$DOC" | rg -q 'not ADR 0004'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md EventsClientTests row must cite ADR 0002 vs 0004 (T-387)"
  exit 1
fi

if ! rg -q 'SessionCounterPondStorageTests' "$DOC" || \
   ! rg 'SessionCounterPondStorageTests' "$DOC" | rg -q 'SESSION_COUNTER_POND_STORAGE' || \
   ! rg 'SessionCounterPondStorageTests' "$DOC" | rg -q 'T-521'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must index SessionCounterPondStorageTests with SESSION_COUNTER_POND_STORAGE and T-521 (T-532)"
  exit 1
fi

pond_tests="$ROOT/Tests/XcoreTests/Clients/SessionCounterPondStorageTests.swift"
if [[ ! -f "$pond_tests" ]] || ! rg -qF '@Suite(.serialized)' "$pond_tests"; then
  echo "SessionCounterPondStorageTests must exist with @Suite(.serialized) — T-523 (T-532)"
  exit 1
fi

if ! rg -q 'AppPhaseRemoteNotificationPayloadTests' "$DOC" || \
   ! rg 'AppPhaseRemoteNotificationPayloadTests' "$DOC" | rg -q 'T-546'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must index AppPhaseRemoteNotificationPayloadTests (T-546; T-547)"
  exit 1
fi

if ! rg -q 'PushNotificationResponseSnapshotTests' "$DOC" || \
   ! rg 'PushNotificationResponseSnapshotTests' "$DOC" | rg -q 'T-555'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must index PushNotificationResponseSnapshotTests (T-555)"
  exit 1
fi

if ! rg -q 'PushNotificationCenterRoutingTests' "$DOC" || \
   ! rg 'PushNotificationCenterRoutingTests' "$DOC" | rg -q 'T-673'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must index PushNotificationCenterRoutingTests (T-673; T-674)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION' "$DOC"; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must link host integration SSOT on routing tests row (T-689)"
  exit 1
fi

if ! rg -q 'PushNotificationsClientTests' "$DOC" || ! rg 'PushNotificationsClientTests' "$DOC" | rg -q 'T-690'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must index PushNotificationsClientTests deliver API (T-691)"
  exit 1
fi

push_client_tests="$ROOT/Tests/XcoreTests/Clients/PushNotificationsClientTests.swift"
if [[ ! -f "$push_client_tests" ]] || ! rg -q 'deliverOpenedAppFromNotificationForwardsSnapshot' "$push_client_tests"; then
  echo "PushNotificationsClientTests must include deliverOpenedAppFromNotificationForwardsSnapshot (T-694)"
  exit 1
fi

if ! rg -q 'registerThenFinishInvokesCompletion' "$push_client_tests"; then
  echo "PushNotificationsClientTests must include registerThenFinishInvokesCompletion (T-698)"
  exit 1
fi

if ! rg -qF '@Suite(.serialized)' "$push_client_tests"; then
  echo "PushNotificationsClientTests must use @Suite(.serialized) (T-698)"
  exit 1
fi

if ! rg -q 'registerThenFinishInvokesCompletion' "$push_client_tests"; then
  echo "PushNotificationsClientTests must include registerThenFinishInvokesCompletion (T-711)"
  exit 1
fi

address_result_tests="$ROOT/Tests/XcoreTests/Clients/AddressSearchResultTests.swift"
if [[ ! -f "$address_result_tests" ]] || ! rg -q 'equalityUsesTitleAndSubtitle' "$address_result_tests"; then
  echo "AddressSearchResultTests must include equalityUsesTitleAndSubtitle (T-706)"
  exit 1
fi
if ! rg -q 'fromCompletionDisplayStringsPreservesOrderAndFields' "$address_result_tests"; then
  echo "AddressSearchResultTests must cover fromCompletionDisplayStrings mapper (T-728)"
  exit 1
fi
if ! rg -q 'requestUsesCommaJoinedTitleAndSubtitle' "$address_result_tests"; then
  echo "AddressSearchResultTests must cover request() naturalLanguageQuery (T-763)"
  exit 1
fi

live_address_tests="$ROOT/Tests/XcoreTests/Clients/LiveAddressSearchClientTests.swift"
if [[ ! -f "$live_address_tests" ]] || ! rg -q 'suggestionResultsEmptyForBlankQuery' "$live_address_tests"; then
  echo "LiveAddressSearchClientTests must cover suggestionResults blank query (T-733)"
  exit 1
fi

if ! rg 'LiveAddressSearchClientTests' "$DOC" | rg -q 'T-737' || ! rg 'LiveAddressSearchClientTests' "$DOC" | rg -q 'addressSearchRequest'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS must cite LiveAddressSearchClientTests T-737 addressSearchRequest (T-740)"
  exit 1
fi

if ! rg -q 'AddressSearchResultTests' "$DOC" || ! rg 'AddressSearchResultTests' "$DOC" | rg -q 'T-705'; then
  echo "DEPENDENCY_SUPPLEMENTAL_TESTS.md must index AddressSearchResultTests (T-706)"
  exit 1
fi

errors=0
while IFS='|' read -r _ path _; do
  path="$(echo "$path" | tr -d '`' | sed 's/^ *//;s/ *$//')"
  [[ -z "$path" || "$path" == "File" ]] && continue
  [[ "$path" != Tests/* ]] && continue
  if [[ ! -f "$ROOT/$path" ]]; then
    echo "DEPENDENCY_SUPPLEMENTAL_TESTS: missing $path"
    errors=1
  fi
done < <(awk '/^\| `Tests/,/^## / { if ($0 ~ /^## / && $0 !~ /^## Enforcement/) exit; print }' "$DOC")

if [[ "$errors" -ne 0 ]]; then
  exit 1
fi

echo "Dependency supplemental tests SSOT passed."