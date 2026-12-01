#!/usr/bin/env bash
# Ensures dependency client shape drift (protocol / typealias / struct) matches ENTROPY_INVENTORY.md.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INVENTORY="$ROOT/docs/architecture/ENTROPY_INVENTORY.md"
DEPS="$ROOT/Sources/Xcore/Swift/Dependencies"
ADDRESS_SEARCH_DOC="$ROOT/docs/architecture/ADDRESS_SEARCH_CLIENT.md"
PUSH_NOTIFICATIONS_DOC="$ROOT/docs/architecture/PUSH_NOTIFICATIONS_CLIENT.md"
EVENTS_CLIENT_DOC="$ROOT/docs/architecture/EVENTS_CLIENT.md"
ADDRESS_SEARCH_DIR="$DEPS/AddressSearch"
AUDIO_PLAYER_DOC="$ROOT/docs/architecture/AUDIO_PLAYER_CLIENT.md"
AUDIO_LIVE="$DEPS/AudioPlayerClient/AudioPlayerClient+Live.swift"
AUDIO_LIVE_ENGINE="$DEPS/AudioPlayerClient/AudioPlayerClient+LiveEngine.swift"
SESSION_COUNTER_DOC="$ROOT/docs/architecture/SESSION_COUNTER_CLIENT.md"
SESSION_LIVE="$DEPS/SessionCounter/SessionCounterClient+Live.swift"
SESSION_LIVE_ENGINE="$DEPS/SessionCounter/SessionCounterClient+LiveEngine.swift"
REQUEST_REVIEW_DOC="$ROOT/docs/architecture/REQUEST_REVIEW_CLIENT.md"
HAPTIC_FEEDBACK_DOC="$ROOT/docs/architecture/HAPTIC_FEEDBACK_CLIENT.md"
HAPTIC_LIVE="$DEPS/HapticFeedback/HapticFeedback+Live.swift"

expected_protocol=0
expected_typealias=1
expected_host_wired=2

doc_protocol="$(
  awk -F'|' '/^\| Protocol \+ conformers \|/ { gsub(/^ +| +$/, "", $3); print $3; exit }' "$INVENTORY"
)"
doc_typealias="$(
  awk -F'|' '/^\| Typealias over `EventsClient` \|/ { gsub(/^ +| +$/, "", $3); print $3; exit }' "$INVENTORY"
)"
doc_host_wired="$(
  awk -F'|' '/Host-wired/ { gsub(/^ +| +$/, "", $3); print $3; exit }' "$INVENTORY"
)"

if [[ -z "$doc_protocol" || -z "$doc_typealias" || -z "$doc_host_wired" ]]; then
  echo "Could not read dependency client shape counts from ENTROPY_INVENTORY.md"
  exit 1
fi

[[ "$doc_protocol" == "$expected_protocol" ]] || {
  echo "ENTROPY_INVENTORY protocol client count must be $expected_protocol (got $doc_protocol)"
  exit 1
}

[[ "$doc_typealias" == "$expected_typealias" ]] || {
  echo "ENTROPY_INVENTORY EventsClient typealias count must be $expected_typealias (got $doc_typealias)"
  exit 1
}

[[ "$doc_host_wired" == "$expected_host_wired" ]] || {
  echo "ENTROPY_INVENTORY host-wired client count must be $expected_host_wired (got $doc_host_wired)"
  exit 1
}

live_protocol=0
while IFS= read -r _; do
  live_protocol=$((live_protocol + 1))
done < <(rg --no-heading 'public protocol \w+Client' "$DEPS" --glob '*.swift' || true)

[[ "$live_protocol" == "$expected_protocol" ]] || {
  echo "Expected $expected_protocol public protocol client(s) under Swift/Dependencies; found $live_protocol"
  exit 1
}

live_typealias=0
while IFS= read -r line; do
  [[ "$line" == *"EventsClient.swift:"* ]] && continue
  live_typealias=$((live_typealias + 1))
done < <(rg --no-heading 'typealias \w+Client = EventsClient' "$DEPS" --glob '*.swift' || true)

[[ "$live_typealias" == "$expected_typealias" ]] || {
  echo "Expected $expected_typealias EventsClient typealias client(s); found $live_typealias"
  exit 1
}

if ! rg -q 'typealias AppPhaseClient = EventsClient' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhaseClient must remain the EventsClient typealias client"
  exit 1
fi

APP_PHASE_CONFORMANCES="$DEPS/AppPhase/AppPhase+Conformances.swift"
if [[ ! -f "$APP_PHASE_CONFORMANCES" ]]; then
  echo "Missing AppPhase+Conformances.swift (T-544 module split)"
  exit 1
fi

if rg -q '// 1\. Create AppDelegate to send events' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhaseClient.swift must not duplicate integration guide (SSOT: PhaseForwarderAppDelegate, T-544)"
  exit 1
fi

if ! rg -q 'PhaseForwarderAppDelegate' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhaseClient.swift must point integration SSOT to PhaseForwarderAppDelegate (T-544)"
  exit 1
fi

if ! rg -q 'remoteNotificationReceived\(userInfoJSON:' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhase.remoteNotificationReceived must use userInfoJSON Data (ADR 0012 T-546)"
  exit 1
fi

if [[ ! -f "$DEPS/AppPhase/AppPhaseRemoteNotificationPayload.swift" ]]; then
  echo "Missing AppPhaseRemoteNotificationPayload.swift (ADR 0012 T-546)"
  exit 1
fi

if [[ ! -f "$DEPS/AppPhase/AppPhasePayloadSnapshotEncoding.swift" ]]; then
  echo "Missing AppPhasePayloadSnapshotEncoding.swift (ADR 0012 T-575)"
  exit 1
fi

if ! rg -q 'AppPhasePayloadSnapshotEncoding' "$DEPS/AppPhase/AppPhaseRemoteNotificationPayload.swift"; then
  echo "AppPhaseRemoteNotificationPayload must use AppPhasePayloadSnapshotEncoding (T-574)"
  exit 1
fi

if rg -q 'enum AppPhasePayloadSnapshotEncoding' "$DEPS/AppPhase/AppPhaseLaunchAndOpenURLPayload.swift"; then
  echo "AppPhasePayloadSnapshotEncoding must live in AppPhasePayloadSnapshotEncoding.swift (T-575)"
  exit 1
fi

if ! rg -q 'AppPhasePayloadSnapshotEncoding' "$DEPS/AppPhase/AppPhaseLaunchAndOpenURLPayload.swift"; then
  echo "AppPhaseLaunchAndOpenURLPayload must use AppPhasePayloadSnapshotEncoding (T-576)"
  exit 1
fi

app_phase_json_violations=$(rg -l 'JSONSerialization' "$DEPS/AppPhase" 2>/dev/null | rg -v 'AppPhasePayloadSnapshotEncoding\.swift$' || true)
if [[ -n "$app_phase_json_violations" ]]; then
  echo "JSONSerialization in AppPhase/ only allowed in AppPhasePayloadSnapshotEncoding.swift (T-576)"
  echo "$app_phase_json_violations"
  exit 1
fi

if ! rg -q 'launched\(launchOptionsJSON:' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhase.launched must use launchOptionsJSON (ADR 0012 T-548)"
  exit 1
fi

if ! rg -q 'openURL\(URL, optionsJSON:' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhase.openURL must use optionsJSON (ADR 0012 T-548)"
  exit 1
fi

if [[ ! -f "$DEPS/AppPhase/AppPhaseLaunchAndOpenURLPayload.swift" ]]; then
  echo "Missing AppPhaseLaunchAndOpenURLPayload.swift (ADR 0012 T-548)"
  exit 1
fi

if ! rg -q 'continueUserActivity\(AppPhaseUserActivitySnapshot\)' "$DEPS/AppPhase/AppPhaseClient.swift"; then
  echo "AppPhase.continueUserActivity must use AppPhaseUserActivitySnapshot (ADR 0012 T-549)"
  exit 1
fi

if [[ ! -f "$DEPS/AppPhase/AppPhaseUserActivitySnapshot.swift" ]]; then
  echo "Missing AppPhaseUserActivitySnapshot.swift (ADR 0012 T-549)"
  exit 1
fi

if [[ ! -f "$EVENTS_CLIENT_DOC" ]]; then
  echo "Missing docs/architecture/EVENTS_CLIENT.md"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$EVENTS_CLIENT_DOC"; then
  echo "EVENTS_CLIENT.md must reference audit_dependency_client_shapes.sh"
  exit 1
fi

if ! rg -q 'AppPhaseClient' "$EVENTS_CLIENT_DOC"; then
  echo "EVENTS_CLIENT.md must document AppPhaseClient as sole in-package typealias"
  exit 1
fi

if ! rg -q 'EventsClientTests' "$EVENTS_CLIENT_DOC"; then
  echo "EVENTS_CLIENT.md must document EventsClientTests (T-210)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$EVENTS_CLIENT_DOC"; then
  echo "EVENTS_CLIENT.md must link LAYOUT_INDEXES.md (T-238)"
  exit 1
fi

if ! rg -q 'T-550' "$EVENTS_CLIENT_DOC" || rg -q '@unchecked Sendable` on `AppPhase' "$EVENTS_CLIENT_DOC"; then
  echo "EVENTS_CLIENT.md must cite plain Sendable AppPhase (T-550), not @unchecked AppPhase"
  exit 1
fi

EVENTS_CLIENT_TESTS="$ROOT/Tests/XcoreTests/Clients/EventsClientTests.swift"
if [[ ! -f "$EVENTS_CLIENT_TESTS" ]]; then
  echo "Missing EventsClientTests.swift (EVENTS_CLIENT.md SSOT)"
  exit 1
fi

if [[ ! -f "$ADDRESS_SEARCH_DOC" ]]; then
  echo "Missing docs/architecture/ADDRESS_SEARCH_CLIENT.md"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$ADDRESS_SEARCH_DOC"; then
  echo "ADDRESS_SEARCH_CLIENT.md must reference audit_dependency_client_shapes.sh"
  exit 1
fi

if ! rg -q 'P-001' "$ADDRESS_SEARCH_DOC"; then
  echo "ADDRESS_SEARCH_CLIENT.md must document P-001"
  exit 1
fi

if ! rg -q 'AddressSearch/Client|nested.*Client' "$ADDRESS_SEARCH_DOC"; then
  echo "ADDRESS_SEARCH_CLIENT.md must document nested Client/ layout (T-188)"
  exit 1
fi

if ! rg -q 'audit_dependency_layout' "$ADDRESS_SEARCH_DOC"; then
  echo "ADDRESS_SEARCH_CLIENT.md must reference audit_dependency_layout.sh (T-188)"
  exit 1
fi

if ! rg -q 'public struct AddressSearchClient: Sendable' "$DEPS/AddressSearch/Client/AddressSearchClient.swift"; then
  echo "AddressSearchClient must be a public struct client (ADR 0002)"
  exit 1
fi

ADDRESS_RESULT="$DEPS/AddressSearch/Client/AddressSearchResult.swift"
if ! rg -qF 'static func from(completions:' "$ADDRESS_RESULT" || ! rg -qF 'from(completions:' "$ADDRESS_SEARCH_DOC"; then
  echo "AddressSearchResult.from(completions:) SSOT required (T-702)"
  exit 1
fi
if ! rg -qF 'fromCompletionDisplayStrings' "$ADDRESS_RESULT"; then
  echo "AddressSearchResult.fromCompletionDisplayStrings required for mapper tests (T-728)"
  exit 1
fi
if ! rg -qF 'fromMapItems' "$ADDRESS_RESULT"; then
  echo "AddressSearchResult.fromMapItems required for P-005 search rows (T-734)"
  exit 1
fi

if rg -q '(class|struct) \w+: AddressSearchClient' "$ADDRESS_SEARCH_DIR" --glob '*.swift' 2>/dev/null; then
  echo "AddressSearchClient protocol conformers are forbidden (use struct client variants)"
  exit 1
fi

if [[ ! -f "$PUSH_NOTIFICATIONS_DOC" ]]; then
  echo "Missing docs/architecture/PUSH_NOTIFICATIONS_CLIENT.md"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must reference audit_dependency_client_shapes.sh"
  exit 1
fi

if ! rg -q 'LivePushNotificationsClient' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document Sendable engine split (T-276)"
  exit 1
fi

if ! rg -q 'finishOpenedAppFromNotificationResponse' "$PUSH_NOTIFICATIONS_DOC" || ! rg -q 'PushNotificationResponseSnapshot' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document T-555 snapshot + finish closure"
  exit 1
fi

if ! rg -q 'deliverOpenedAppFromNotification' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document deliverOpenedAppFromNotification (T-690)"
  exit 1
fi

if ! rg -q 'registerOpenedNotificationResponseCompletion' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document registerOpenedNotificationResponseCompletion (T-695)"
  exit 1
fi

if ! rg -q 'T-717' "$PUSH_NOTIFICATIONS_DOC" || ! rg -q 'PushNotificationCenterRouting' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document P-004 closure T-717 host routing"
  exit 1
fi

PUSH_CLIENT="$DEPS/PushNotificationsClient/PushNotificationsClient.swift"
if ! rg -q 'deliverOpenedAppFromNotification' "$PUSH_CLIENT"; then
  echo "PushNotificationsClient must expose deliverOpenedAppFromNotification (T-690)"
  exit 1
fi

if ! rg -q 'registerOpenedNotificationResponseCompletion' "$PUSH_CLIENT"; then
  echo "PushNotificationsClient must expose registerOpenedNotificationResponseCompletion (T-695)"
  exit 1
fi

PUSH_LIVE="$DEPS/PushNotificationsClient/PushNotificationsClient+Live.swift"
if rg -q 'struct LiveConfiguration' "$PUSH_CLIENT" || rg -qF 'live(configuration:' "$PUSH_LIVE"; then
  echo "PushNotificationsClient must not expose LiveConfiguration after P-004 closure (T-717)"
  exit 1
fi
if [[ -f "$DEPS/PushNotificationsClient/PushNotificationsClient+LiveDelegate.swift" ]]; then
  echo "PushNotificationsClient+LiveDelegate.swift must be removed (T-717)"
  exit 1
fi

if ! rg -q 'registerOpenedNotificationResponseCompletion' "$PUSH_NOTIFICATIONS_DOC" || ! rg -q 'finishOpenedAppFromNotificationResponse' "$PUSH_NOTIFICATIONS_DOC"; then
  echo "PUSH_NOTIFICATIONS_CLIENT.md must document host completion path (T-695)"
  exit 1
fi

if [[ ! -f "$DEPS/PushNotificationsClient/PushNotificationResponseSnapshot.swift" ]]; then
  echo "PushNotificationResponseSnapshot.swift required in PushNotificationsClient/ (T-555)"
  exit 1
fi

if ! rg -q 'public struct PushNotificationsClient: Sendable' "$DEPS/PushNotificationsClient/PushNotificationsClient.swift"; then
  echo "PushNotificationsClient must be a public struct client (ADR 0002)"
  exit 1
fi

if [[ ! -f "$AUDIO_PLAYER_DOC" ]]; then
  echo "Missing docs/architecture/AUDIO_PLAYER_CLIENT.md"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$AUDIO_PLAYER_DOC"; then
  echo "AUDIO_PLAYER_CLIENT.md must reference audit_dependency_client_shapes.sh"
  exit 1
fi

if ! rg -q 'LockIsolated\(LiveAudioClient' "$AUDIO_LIVE"; then
  echo "AudioPlayerClient.live must use LockIsolated holder (E-007)"
  exit 1
fi

if [[ ! -f "$AUDIO_LIVE_ENGINE" ]] || ! rg -q 'final class LiveAudioClient: Sendable' "$AUDIO_LIVE_ENGINE"; then
  echo "LiveAudioClient must be plain Sendable in AudioPlayerClient+LiveEngine.swift (T-627)"
  exit 1
fi

if rg -q '@unchecked Sendable' "$AUDIO_LIVE_ENGINE" 2>/dev/null; then
  echo "AudioPlayerClient+LiveEngine.swift must not use @unchecked Sendable (T-627)"
  exit 1
fi

if rg -q 'class LiveAudioClient' "$AUDIO_LIVE" 2>/dev/null; then
  echo "LiveAudioClient must not be defined in AudioPlayerClient+Live.swift (T-611)"
  exit 1
fi

if [[ ! -f "$SESSION_COUNTER_DOC" ]]; then
  echo "Missing docs/architecture/SESSION_COUNTER_CLIENT.md"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$SESSION_COUNTER_DOC"; then
  echo "SESSION_COUNTER_CLIENT.md must reference audit_dependency_client_shapes.sh"
  exit 1
fi

if ! rg -q 'incrementAndRequestReviewIfNeeded' "$SESSION_COUNTER_DOC"; then
  echo "SESSION_COUNTER_CLIENT.md must document incrementAndRequestReviewIfNeeded live wiring (T-520)"
  exit 1
fi

if [[ ! -f "$REQUEST_REVIEW_DOC" ]]; then
  echo "Missing docs/architecture/REQUEST_REVIEW_CLIENT.md (T-506)"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$REQUEST_REVIEW_DOC"; then
  echo "REQUEST_REVIEW_CLIENT.md must reference audit_dependency_client_shapes.sh (T-509)"
  exit 1
fi

if [[ ! -f "$HAPTIC_FEEDBACK_DOC" ]]; then
  echo "Missing docs/architecture/HAPTIC_FEEDBACK_CLIENT.md (T-511)"
  exit 1
fi

if ! rg -q 'audit_dependency_client_shapes' "$HAPTIC_FEEDBACK_DOC"; then
  echo "HAPTIC_FEEDBACK_CLIENT.md must reference audit_dependency_client_shapes.sh (T-511)"
  exit 1
fi

if [[ ! -f "$HAPTIC_LIVE" ]]; then
  echo "Missing HapticFeedback+Live.swift"
  exit 1
fi

if ! rg -q 'UIImpactFeedbackGenerator\(style: style\)' "$HAPTIC_LIVE"; then
  echo "HapticFeedback+Live must wire impact FeedbackStyle via UIImpactFeedbackGenerator(style: style) (T-511)"
  exit 1
fi

if [[ ! -f "$SESSION_LIVE_ENGINE" ]] || ! rg -q 'struct LiveSessionCounterClient: Sendable' "$SESSION_LIVE_ENGINE"; then
  echo "LiveSessionCounterClient must be Sendable struct in SessionCounterClient+LiveEngine.swift (T-248; T-612)"
  exit 1
fi

if rg -q 'struct LiveSessionCounterClient' "$SESSION_LIVE" 2>/dev/null; then
  echo "LiveSessionCounterClient must not be defined in SessionCounterClient+Live.swift (T-612)"
  exit 1
fi

live_host_wired=0
for relative in AppMonitoring/AppMonitoring.swift AppStatus/AppStatusClient.swift; do
  if rg -q 'static let liveValue:.*= \.unimplemented' "$DEPS/$relative"; then
    live_host_wired=$((live_host_wired + 1))
  fi
done

[[ "$live_host_wired" == "$expected_host_wired" ]] || {
  echo "Expected $expected_host_wired host-wired dependency client(s); found $live_host_wired"
  exit 1
}

LAYOUT="$ROOT/docs/architecture/DEPENDENCY_LAYOUT.md"
if ! rg -q 'Host-wired' "$LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must document host-wired clients (T-177)"
  exit 1
fi

if ! rg -q 'HOST_WIRED' "$ROOT/BuildTools/Scripts/audit_dependency_layout.sh"; then
  echo "audit_dependency_layout.sh must enforce HOST_WIRED (T-177)"
  exit 1
fi

echo "Dependency client shapes audit passed (protocol $live_protocol, EventsClient typealias $live_typealias, host-wired $live_host_wired, AddressSearchClient struct)."