#!/usr/bin/env bash
# Enforces macOS-CI-proven @unchecked holds (UNCHECKED_SENDABLE_CI_EVIDENCE.md).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SOURCES="$ROOT/Sources/Xcore"
EVIDENCE="$ROOT/docs/architecture/UNCHECKED_SENDABLE_CI_EVIDENCE.md"

if [[ ! -f "$EVIDENCE" ]]; then
  echo "Missing UNCHECKED_SENDABLE_CI_EVIDENCE.md"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must link LAYOUT_INDEXES.md (T-242)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$EVIDENCE" || ! rg -q 'T-446' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must link product gates T-446 (T-486)"
  exit 1
fi

if ! rg -q 'T-589' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must cite product-gate doc mesh T-589 (T-594)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$EVIDENCE" || ! rg -q 'T-439' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must cite package buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'T-730' "$EVIDENCE" || ! rg -q '92640c54' "$EVIDENCE" || ! rg -q '46663694328' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document T-730 macOS proof (T-731)"
  exit 1
fi

if ! rg -q 'T-722' "$EVIDENCE" || ! rg -q '53e963db' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must retain T-722 P-004 proof (T-731)"
  exit 1
fi

if ! rg -q 'T-735' "$EVIDENCE" || ! rg -q '2b1fb560' "$EVIDENCE" || ! rg -q '46676706630' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document T-735 macOS proof (T-735)"
  exit 1
fi

if ! rg -q 'T-738' "$EVIDENCE" || ! rg -q 'd32758c1' "$EVIDENCE" || ! rg -q '46685295434' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document T-738 macOS proof (T-738)"
  exit 1
fi

if ! rg -q 'T-741' "$EVIDENCE" || ! rg -q '56e3a891' "$EVIDENCE" || ! rg -q '46690107891' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document T-741 macOS proof (T-741)"
  exit 1
fi

if ! rg -q 'T-748' "$EVIDENCE" || ! rg -q '9c90a8ef' "$EVIDENCE" || ! rg -q '46717150183' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document T-748 macOS proof (T-748)"
  exit 1
fi

if ! rg -q 'T-764' "$EVIDENCE" || ! rg -q '15954855' "$EVIDENCE" || ! rg -q '46735301629' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document T-764 macOS proof (T-764)"
  exit 1
fi

if ! rg -q 'Recording macOS proof' "$EVIDENCE" || ! rg -q 'conclusion: success' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document macOS proof verification (T-752)"
  exit 1
fi

fail=0

if rg -q 'RegexValidationPattern' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  echo "Must not reintroduce RegexValidationPattern (E-005 closed T-637)"
  fail=1
fi

if rg -q 'func regex<.*Regex<' "$SOURCES/Swift/Components/Validation/ValidationRule+Rules.swift" 2>/dev/null; then
  echo "ValidationRule.regex(Regex) removed T-637; use regex(String) (E-005)"
  fail=1
fi

if rg -q 'DoneSubscriberCancellables' "$SOURCES/Swift/Components/Combine/Publisher+Extensions.swift"; then
  echo "Publisher.done must not use global DoneSubscriberCancellables (T-633)"
  fail=1
fi

if ! rg -q 'DoneSubscriptionLifetime' "$SOURCES/Swift/Components/Combine/Publisher+Extensions.swift"; then
  echo "Publisher.done must use per-call DoneSubscriptionLifetime (T-633)"
  fail=1
fi

if rg -q '@unchecked Sendable' "$SOURCES/Swift/Components/Combine/Publisher+Extensions.swift"; then
  echo "Publisher+Extensions must have no @unchecked Sendable after T-633"
  fail=1
fi

if rg -q 'LockIsolated\(Set<AnyCancellable>\)' "$SOURCES/Swift/Components/Combine/Publisher+Extensions.swift"; then
  echo "Publisher.done must not use LockIsolated<Set<AnyCancellable>> (CI E-006)"
  fail=1
fi

POPUP="$SOURCES/SwiftUI/Components/Popup/Popup.swift"
if [[ ! -f "$POPUP" ]] || rg -q 'TransitionStorage' "$POPUP"; then
  echo "Must not reintroduce Popup.TransitionStorage (E-001 closed T-639; POPUP_COMPONENT.md)"
  fail=1
fi

if [[ ! -f "$POPUP" ]] || ! rg -q 'enum Transition: Hashable, Sendable' "$POPUP"; then
  echo "Popup must use Sendable Popup.Transition (T-639)"
  fail=1
fi

if ! rg -q 'struct AssociatedObjectKey: @unchecked Sendable' "$SOURCES/Cocoa/Protocols/ExtensibleByAssociatedObject.swift"; then
  echo "AssociatedObjectKey must remain @unchecked Sendable (CI E-003)"
  fail=1
fi

if rg -q '@unchecked Sendable' "$SOURCES/SwiftUI/Components/Pond/Variants/Pond+UserDefaults.swift"; then
  echo "Must not use @unchecked on UserDefaultsPond (E-002 closed T-641; suiteName backend)"
  fail=1
fi

if ! rg -q 'struct UserDefaultsPond: Pond, Sendable' "$SOURCES/SwiftUI/Components/Pond/Variants/Pond+UserDefaults.swift"; then
  echo "UserDefaultsPond must be plain Sendable (T-641)"
  fail=1
fi

POND_KEY="$SOURCES/SwiftUI/Components/Pond/PondKey.swift"
if [[ ! -f "$POND_KEY" ]] || ! rg -q 'enum Storage: Hashable, Sendable' "$POND_KEY"; then
  echo "PondKey.Storage must be plain Sendable (T-643; KeychainAuthenticationPolicy token)"
  fail=1
fi
if rg -q 'enum Storage: Hashable, @unchecked Sendable' "$POND_KEY"; then
  echo "PondKey.Storage must not use @unchecked Sendable (E-002b; use KeychainAuthenticationPolicy)"
  fail=1
fi
if ! rg -q 'struct KeychainAuthenticationPolicy: Sendable' "$POND_KEY"; then
  echo "PondKey.KeychainAuthenticationPolicy Sendable token required (T-643)"
  fail=1
fi

if ! rg -q 'extension ValuePublisher: @unchecked Sendable' "$SOURCES/Swift/Components/Combine/ValuePublisher.swift"; then
  echo "ValuePublisher must keep @unchecked conditional Sendable (CI E-004)"
  fail=1
fi

if rg -q 'LockIsolated<NSCache' "$SOURCES/Swift/Components/Cache/Cache.swift"; then
  echo "Cache must not use LockIsolated<NSCache> (CI E-009)"
  fail=1
fi

if ! rg -q 'class Cache<.*Value: Sendable>: @unchecked Sendable' "$SOURCES/Swift/Components/Cache/Cache.swift"; then
  echo "Cache must be @unchecked Sendable with Value: Sendable (E-009e T-658)"
  fail=1
fi

if ! rg -q 'E-009e' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document E-009e Cache plain Sendable revert (T-658)"
  exit 1
fi

image_fetcher="$SOURCES/Cocoa/Components/UIImage/ImageFetcher/ImageFetcher+Default.swift"
if rg -q 'class ImageMemoryCache: Sendable' "$image_fetcher"; then
  echo "ImageMemoryCache must not conform to Sendable (CI E-009c T-656)"
  fail=1
fi

if ! rg -q 'E-009c' "$EVIDENCE" || ! rg -q 'ImageMemoryCache' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document E-009c ImageMemoryCache (T-656)"
  exit 1
fi

legacy_format="$SOURCES/Swift/Components/DatesTimers/Date/Format/Date+LegacyFormatStyle.swift"
if rg -q 'class FormatterCache: Sendable' "$legacy_format"; then
  echo "FormatterCache must not conform to Sendable (CI E-009d T-657)"
  fail=1
fi

if ! rg -q 'E-009d' "$EVIDENCE" || ! rg -q 'FormatterCache' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document E-009d FormatterCache (T-657)"
  exit 1
fi

if ! rg -q 'E-014' "$EVIDENCE" || ! rg -q 'LiveAddressSearchCompleterDelegate' "$EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE.md must document E-014 AddressSearch MainActor attempt (T-664)"
  exit 1
fi

CACHE="$SOURCES/Swift/Components/Cache/Cache.swift"
if rg -q 'CacheNSCacheDelegate' "$CACHE"; then
  echo "CacheNSCacheDelegate removed — budget 9→8 (T-660)"
  fail=1
fi

if rg -q 'DelegateWrapper' "$CACHE"; then
  echo "Cache must not use nested DelegateWrapper name (T-294)"
  fail=1
fi

FORMATTER_BRIDGE="$SOURCES/Swift/Extensions/Codable/FormatStyle/CodingFormatStyle+Formatter.swift"
if [[ -f "$FORMATTER_BRIDGE" ]]; then
  echo "FormatterCodingFormatStyle bridge removed T-635; delete CodingFormatStyle+Formatter.swift"
  fail=1
fi

if rg -q 'FormatterCodingFormatStyle' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  echo "Must not reintroduce FormatterCodingFormatStyle (E-010 closed T-635)"
  fail=1
fi

AUDIO_LIVE="$SOURCES/Swift/Dependencies/AudioPlayerClient/AudioPlayerClient+Live.swift"
AUDIO_LIVE_ENGINE="$SOURCES/Swift/Dependencies/AudioPlayerClient/AudioPlayerClient+LiveEngine.swift"

if rg -q 'struct LiveAudioClient: Sendable' "$AUDIO_LIVE" "$AUDIO_LIVE_ENGINE" 2>/dev/null; then
  echo "LiveAudioClient must not be a plain Sendable struct (CI E-011)"
  fail=1
fi

if rg -q 'class LiveAudioClient: @unchecked Sendable' "$AUDIO_LIVE_ENGINE" 2>/dev/null; then
  echo "LiveAudioClient must not use @unchecked Sendable (T-627 E-011)"
  fail=1
fi

if [[ ! -f "$AUDIO_LIVE_ENGINE" ]] || ! rg -q 'final class LiveAudioClient: Sendable' "$AUDIO_LIVE_ENGINE"; then
  echo "LiveAudioClient must be plain Sendable in AudioPlayerClient+LiveEngine.swift (T-627)"
  fail=1
fi

if ! rg -q 'LiveAudioPlayerSession' "$AUDIO_LIVE_ENGINE" || ! rg -q '@MainActor' "$AUDIO_LIVE_ENGINE"; then
  echo "LiveAudioClient must retain AVAudioPlayer in @MainActor LiveAudioPlayerSession (T-627)"
  fail=1
fi

if rg -q 'class LiveAudioClient' "$AUDIO_LIVE" 2>/dev/null; then
  echo "LiveAudioClient must not be defined in AudioPlayerClient+Live.swift (T-611)"
  fail=1
fi

if rg -q 'LockIsolated\(LivePushNotificationsClient' "$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+Live.swift"; then
  echo "PushNotificationsClient.live must not use LockIsolated holder (CI E-012)"
  fail=1
fi

if ! rg -q 'class LivePushNotificationsClient: Sendable' "$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+Live.swift"; then
  echo "LivePushNotificationsClient must be Sendable with NSObject delegate split (T-276)"
  fail=1
fi

PUSH_DELEGATE="$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+LiveDelegate.swift"
if [[ -f "$PUSH_DELEGATE" ]]; then
  echo "PushNotificationsClient+LiveDelegate.swift must be removed (P-004 T-717)"
  fail=1
fi

PUSH_LIVE="$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+Live.swift"
PUSH_ROUTING="$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationCenterRouting.swift"
if [[ ! -f "$PUSH_ROUTING" ]] || ! rg -q 'enum PushNotificationCenterRouting' "$PUSH_ROUTING"; then
  echo "Missing PushNotificationCenterRouting.swift SSOT (T-673; ADR 0013)"
  fail=1
fi

if ! rg -qF 'foregroundAppPhase(userInfo:' "$PUSH_ROUTING" || \
   ! rg -qF 'foregroundAppPhase(for notification:' "$PUSH_ROUTING"; then
  echo "PushNotificationCenterRouting must expose foregroundAppPhase userInfo + notification APIs (T-682)"
  fail=1
fi
if ! rg -q 'func deliverOpenedAppFromNotification' "$PUSH_LIVE"; then
  echo "LivePushNotificationsClient must expose deliverOpenedAppFromNotification (T-690)"
  fail=1
fi

if ! rg -q 'hostOpenedResponseCompletion' "$PUSH_LIVE" || ! rg -q 'registerOpenedNotificationResponseCompletion' "$PUSH_LIVE"; then
  echo "LivePushNotificationsClient must support host opened-response completion (T-695)"
  fail=1
fi

if rg -qF '.delegate = centerDelegate' "$PUSH_LIVE" || rg -q 'LivePushNotificationsCenterDelegate' "$PUSH_LIVE"; then
  echo "LivePushNotificationsClient must not assign package center delegate (P-004 T-717)"
  fail=1
fi

if rg -q 'class LivePushNotificationsClient: NSObject' "$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient+Live.swift"; then
  echo "LivePushNotificationsClient must not subclass NSObject (T-276)"
  fail=1
fi

if rg -q 'LockIsolated\(LiveAddressSearchClient' "$SOURCES/Swift/Dependencies/AddressSearch/Client/AddressSearchClient+Live.swift"; then
  echo "AddressSearchClient.live must not use LockIsolated holder (CI E-012)"
  fail=1
fi

ADDRESS_LIVE="$SOURCES/Swift/Dependencies/AddressSearch/Client/AddressSearchClient+Live.swift"
ADDRESS_CLIENT_DIR="$SOURCES/Swift/Dependencies/AddressSearch/Client"
ADDRESS_DELEGATE="$ADDRESS_CLIENT_DIR/AddressSearchClient+LiveDelegate.swift"

if ! rg -q 'class LiveAddressSearchClient: Sendable' "$ADDRESS_LIVE"; then
  echo "LiveAddressSearchClient must be Sendable with NSObject delegate split (T-256)"
  fail=1
fi

if rg -q '@MainActor' "$ADDRESS_DELEGATE"; then
  echo "LiveAddressSearchCompleterDelegate must not use @MainActor on class (E-014 T-664/T-667)"
  fail=1
fi

if [[ ! -f "$ADDRESS_DELEGATE" ]] || ! rg -q 'class LiveAddressSearchCompleterDelegate: NSObject, MKLocalSearchCompleterDelegate, @unchecked Sendable' "$ADDRESS_DELEGATE"; then
  echo "LiveAddressSearchCompleterDelegate must be @unchecked NSObject in AddressSearchClient+LiveDelegate.swift (T-284; T-597)"
  fail=1
fi

if ! rg -qF 'AddressSearchResult.from(completions:' "$ADDRESS_DELEGATE"; then
  echo "LiveAddressSearchCompleterDelegate must map via AddressSearchResult.from(completions:) (T-702)"
  fail=1
fi

ADDRESS_RESULT="$ADDRESS_CLIENT_DIR/AddressSearchResult.swift"
if [[ ! -f "$ADDRESS_RESULT" ]] || ! rg -qF 'fromCompletionDisplayStrings' "$ADDRESS_RESULT"; then
  echo "AddressSearchResult.fromCompletionDisplayStrings required (T-728; T-731)"
  fail=1
fi
if ! rg -qF 'fromMapItems' "$ADDRESS_RESULT"; then
  echo "AddressSearchResult.fromMapItems required (T-734)"
  fail=1
fi

ADDRESS_LIVE="$SOURCES/Swift/Dependencies/AddressSearch/Client/AddressSearchClient+Live.swift"
if [[ ! -f "$ADDRESS_LIVE" ]] || ! rg -qF 'suggestionResults(matching query:' "$ADDRESS_LIVE" || ! rg -qF 'searchResponse(for request:' "$ADDRESS_LIVE"; then
  echo "LiveAddressSearchClient must expose P-005 suggestionResults/searchResponse prep (T-733)"
  fail=1
fi
if ! rg -qF 'addressSearchRequest(naturalLanguageQuery:' "$ADDRESS_LIVE"; then
  echo "LiveAddressSearchClient must use addressSearchRequest SSOT (T-737)"
  fail=1
fi

if rg -q 'class Delegate: NSObject' "$ADDRESS_CLIENT_DIR" --glob '*.swift'; then
  echo "Address search must not use nested Delegate type (T-285)"
  fail=1
fi

if rg -q 'class LiveAddressSearchClient: NSObject' "$ADDRESS_LIVE"; then
  echo "LiveAddressSearchClient must not subclass NSObject (T-284)"
  fail=1
fi

if ! rg -q 'LockIsolated\(LiveSessionCounterClient' "$SOURCES/Swift/Dependencies/SessionCounter/SessionCounterClient+Live.swift"; then
  echo "SessionCounterClient.live must use LockIsolated holder (CI E-007)"
  fail=1
fi

if ! rg -q 'LockIsolated\(LiveAudioClient' "$AUDIO_LIVE"; then
  echo "AudioPlayerClient.live must use LockIsolated holder (CI E-007)"
  fail=1
fi

if rg -q 'LockIsolated' "$SOURCES/Swift/Dependencies/HapticFeedback/HapticFeedback+Live.swift"; then
  echo "HapticFeedbackClient.live must stay stateless (no LockIsolated; CI E-013)"
  fail=1
fi

if rg -q 'LockIsolated' "$SOURCES/Swift/Dependencies/RequestReview/RequestReviewClient+Live.swift"; then
  echo "RequestReviewClient.live must stay stateless (no LockIsolated; CI E-013)"
  fail=1
fi

PUSH_SNAPSHOT="$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationResponseSnapshot.swift"
if ! rg -q 'struct PushNotificationResponseSnapshot: Sendable' "$PUSH_SNAPSHOT"; then
  echo "PushNotificationResponseSnapshot must be plain Sendable (ADR 0012 T-555)"
  fail=1
fi
PUSH_CLIENT="$SOURCES/Swift/Dependencies/PushNotificationsClient/PushNotificationsClient.swift"
if rg -q 'NotificationReceivedHandler' "$PUSH_CLIENT"; then
  echo "NotificationReceivedHandler removed after ADR 0012 T-555"
  fail=1
fi

APP_PHASE="$SOURCES/Swift/Dependencies/AppPhase/AppPhaseClient.swift"
if rg -q 'enum AppPhase: @unchecked Sendable' "$APP_PHASE"; then
  echo "AppPhase must be plain Sendable after ADR 0012 T-550 (no @unchecked)"
  fail=1
fi
if ! rg -q 'enum AppPhase: Sendable' "$APP_PHASE"; then
  echo "AppPhase must conform to Sendable (T-550)"
  fail=1
fi
if ! rg -q 'AppPhaseRemoteNotificationRegistrationFailure' "$SOURCES/Swift/Dependencies/AppPhase/AppPhaseRemoteNotificationPayload.swift"; then
  echo "AppPhaseRemoteNotificationRegistrationFailure required for Sendable AppPhase (T-550)"
  fail=1
fi

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi

echo "Unchecked Sendable CI holds audit passed (14 evidence rows enforced)."