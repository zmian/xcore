#!/usr/bin/env bash
# PRODUCT_GATES.md must stay in sync with pending gate SSOT docs.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GATES="$ROOT/docs/architecture/PRODUCT_GATES.md"
ARCH="$ROOT/docs/architecture"

required_pending=(
  "P-002:DATE_LEGACY_FORMAT.md"
  "P-003:APP_PHASE_CLIENT.md"
  "P-005:ADDRESS_SEARCH_CLIENT.md"
)
required_resolved=(
  "P-001:ADDRESS_SEARCH_CLIENT.md"
  "P-004:PUSH_NOTIFICATIONS_CLIENT.md"
)

if [[ ! -f "$GATES" ]]; then
  echo "Missing PRODUCT_GATES.md"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$GATES"; then
  echo "PRODUCT_GATES.md must link LAYOUT_INDEXES.md (T-235)"
  exit 1
fi

if ! rg -q 'T-439' "$GATES" || ! rg -q 'UNCHECKED_SENDABLE_ROADMAP' "$GATES"; then
  echo "PRODUCT_GATES.md must link Sendable budget routing (T-446)"
  exit 1
fi

if ! rg -q 'T-585' "$GATES" || ! rg -q 'budget **7**' "$GATES"; then
  echo "PRODUCT_GATES.md P-002 must cite budget 8 SSOT through T-660 (T-660)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION' "$GATES"; then
  echo "PRODUCT_GATES.md P-004 row must link host integration SSOT (T-688)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$GATES"; then
  echo "PRODUCT_GATES.md P-005 row must link observe migration SSOT (T-688)"
  exit 1
fi

if ! rg -q 'T-737' "$GATES" || ! rg -q 'T-733' "$GATES" || ! rg -q 'addressSearchRequest' "$GATES"; then
  echo "PRODUCT_GATES.md P-005 row must cite code prep T-733/T-737 (T-742)"
  exit 1
fi

if ! rg -q 'T-652' "$GATES" || ! rg -q 'T-654' "$GATES"; then
  echo "PRODUCT_GATES.md P-002 must cite T-652/T-654 Cache call-site decouple (T-654)"
  exit 1
fi

if ! rg -q 'T-588' "$GATES" || ! rg -q 'T-550' "$GATES"; then
  echo "PRODUCT_GATES.md P-003 must cite T-550 Sendable + T-588 mesh (T-588)"
  exit 1
fi

if ! rg -q 'T-587' "$GATES" || ! rg -q 'T-587–T-588' "$GATES"; then
  echo "PRODUCT_GATES.md must cite pending gate doc mesh T-587–T-588 (T-589)"
  exit 1
fi

if ! rg -q 'UNCHECKED_SENDABLE_CI_EVIDENCE' "$GATES" || ! rg -q '0009-unchecked-sendable-ci-holds' "$GATES"; then
  echo "PRODUCT_GATES.md must link ADR 0009 / CI evidence (T-490)"
  exit 1
fi

if rg -q 'AppPhase.*@unchecked|@unchecked.*AppPhase' "$GATES"; then
  echo "PRODUCT_GATES P-003 must not claim AppPhase @unchecked (T-550)"
  exit 1
fi

if ! rg -q 'T-550' "$GATES" || ! rg -q 'defaults only' "$GATES"; then
  echo "PRODUCT_GATES P-003 row must cite T-550 plain Sendable + defaults-only scope"
  exit 1
fi

for gate_doc in DATE_LEGACY_FORMAT.md APP_PHASE_CLIENT.md PUSH_NOTIFICATIONS_CLIENT.md ADDRESS_SEARCH_CLIENT.md; do
  path="$ARCH/$gate_doc"
  if ! rg -q 'LAYOUT_INDEXES' "$path"; then
    echo "$gate_doc must link LAYOUT_INDEXES.md (T-239)"
    exit 1
  fi
done

for entry in "${required_pending[@]}"; do
  id="${entry%%:*}"
  doc="${entry#*:}"
  if ! grep -q "| $id |" "$GATES"; then
    echo "PRODUCT_GATES.md must list pending gate $id"
    exit 1
  fi
  if ! grep -q "$doc" "$GATES"; then
    echo "PRODUCT_GATES.md must link $doc for $id"
    exit 1
  fi
  if [[ ! -f "$ARCH/$doc" ]]; then
    echo "Missing SSOT $ARCH/$doc for $id"
    exit 1
  fi
  if ! grep -q "$id" "$ARCH/$doc"; then
    echo "$doc must reference $id"
    exit 1
  fi
  if [[ "$id" == "P-003" ]]; then
    if ! rg -q 'UNCHECKED_SENDABLE' "$ARCH/$doc"; then
      echo "APP_PHASE_CLIENT.md must link UNCHECKED_SENDABLE docs (concurrency vs P-003)"
      exit 1
    fi
    if ! rg -q 'audit_product_gates' "$ARCH/$doc"; then
      echo "APP_PHASE_CLIENT.md must reference audit_product_gates.sh"
      exit 1
    fi
    if ! rg -q 'audit_unchecked_sendable_ci_holds' "$ARCH/$doc"; then
      echo "APP_PHASE_CLIENT.md must reference audit_unchecked_sendable_ci_holds.sh (T-550)"
      exit 1
    fi
    if ! rg -q 'PRODUCT_GATES' "$ARCH/$doc" || ! rg -q 'T-446' "$ARCH/$doc"; then
      echo "APP_PHASE_CLIENT.md must link Sendable gate routing (T-451)"
      exit 1
    fi
    if ! rg -q 'T-546–T-550' "$ARCH/$doc" || ! rg -q 'payload track closed' "$ARCH/$doc"; then
      echo "APP_PHASE_CLIENT.md must document ADR 0012 closure (T-562)"
      exit 1
    fi
  fi
  if [[ "$id" == "P-002" ]]; then
    if ! rg -q 'ENTROPY_INVENTORY' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must link ENTROPY_INVENTORY.md"
      exit 1
    fi
    if ! rg -q 'audit_date_legacy_format' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must reference audit_date_legacy_format.sh"
      exit 1
    fi
    if ! rg -q 'PRODUCT_GATES' "$ARCH/$doc" || ! rg -q 'UNCHECKED_SENDABLE_ROADMAP' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must link Sendable gate routing (T-450)"
      exit 1
    fi
    if ! rg -q 'budget stays \*\*7\*\*' "$ARCH/$doc" || ! rg -q 'T-439' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must cite Sendable budget 7 T-439 (T-717)"
      exit 1
    fi
    if rg -q 'budget stays \*\*8\*\*' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must not cite stale Sendable budget 8 (T-717)"
      exit 1
    fi
    if rg -q 'budget stays \*\*18\*\*' "$ARCH/$doc" || rg -q 'budget \*\*18\*\*' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must not cite stale Sendable budget 18 (T-585)"
      exit 1
    fi
    if rg -q 'budget stays \*\*14\*\*' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must not cite stale Sendable budget 14 (T-647)"
      exit 1
    fi
    if ! rg -q 'T-652' "$ARCH/$doc"; then
      echo "DATE_LEGACY_FORMAT.md must document T-652 FormatterCache decouple (T-653)"
      exit 1
    fi
  fi
  if [[ "$id" == "P-004" ]]; then
    if ! rg -q '0013-host-notification-center-delegate' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must link ADR 0013 (T-672)"
      exit 1
    fi
    if ! rg -q 'DEPENDENCY_PLATFORM_DELEGATE_SPIKE' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must link platform delegate spike (T-672)"
      exit 1
    fi
    if ! rg -q 'audit_product_gates' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must reference audit_product_gates.sh (P-004)"
      exit 1
    fi
    if ! rg -q '8→7' "$ARCH/$doc" || ! rg -q 'LivePushNotificationsCenterDelegate' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md P-004 must document delegate removal lever (T-672)"
      exit 1
    fi
    if ! rg -q 'PushNotificationCenterRouting' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must document PushNotificationCenterRouting SSOT (T-673)"
      exit 1
    fi
    if ! rg -q 'foregroundAppPhase\(userInfo:' "$ARCH/$doc" || ! rg -q 'T-682' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must document foregroundAppPhase(userInfo:) (T-682)"
      exit 1
    fi
    if ! rg -q 'PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must link host integration SSOT (T-685)"
      exit 1
    fi
    if ! rg -q 'deliverOpenedAppFromNotification' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must document deliverOpenedAppFromNotification (T-690)"
      exit 1
    fi
    if ! rg -q 'registerOpenedNotificationResponseCompletion' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must document registerOpenedNotificationResponseCompletion (T-695)"
      exit 1
    fi
    if ! rg -q 'T-717' "$ARCH/$doc" || ! rg -q 'PushNotificationCenterRouting' "$ARCH/$doc"; then
      echo "PUSH_NOTIFICATIONS_CLIENT.md must document P-004 closure T-717"
      exit 1
    fi
  fi
  if [[ "$id" == "P-005" ]]; then
    if ! rg -q '0014-address-search-without-completer' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must link ADR 0014 (T-676)"
      exit 1
    fi
    if ! rg -q 'DEPENDENCY_PLATFORM_DELEGATE_SPIKE' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must link platform delegate spike (T-676)"
      exit 1
    fi
    if ! rg -q 'audit_product_gates' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must reference audit_product_gates.sh (P-005)"
      exit 1
    fi
    if ! rg -q 'E-014' "$ARCH/$doc" || ! rg -q 'LiveAddressSearchCompleterDelegate' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md P-005 must document delegate removal + E-014 (T-676)"
      exit 1
    fi
    if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must link observe migration SSOT (T-686)"
      exit 1
    fi
    if ! rg -qF 'from(completions:' "$ARCH/$doc" || ! rg -q 'T-702' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must document AddressSearchResult.from(completions:) (T-702)"
      exit 1
    fi
  fi
done

OBSERVE_MIGRATION="$ARCH/ADDRESS_SEARCH_OBSERVE_MIGRATION.md"
if [[ ! -f "$OBSERVE_MIGRATION" ]] || ! rg -qF 'from(completions:' "$OBSERVE_MIGRATION" || ! rg -q 'T-702' "$OBSERVE_MIGRATION"; then
  echo "ADDRESS_SEARCH_OBSERVE_MIGRATION.md must cite AddressSearchResult.from(completions:) (T-702)"
  exit 1
fi
if ! rg -q 'rank \*\*1\*\*' "$OBSERVE_MIGRATION" || ! rg -q '7→6' "$OBSERVE_MIGRATION"; then
  echo "ADDRESS_SEARCH_OBSERVE_MIGRATION.md must document P-005 rank 1 / 7→6 (T-724)"
  exit 1
fi
if ! rg -q 'fromCompletionDisplayStrings' "$OBSERVE_MIGRATION" || ! rg -q 'T-728' "$OBSERVE_MIGRATION"; then
  echo "ADDRESS_SEARCH_OBSERVE_MIGRATION.md must cite fromCompletionDisplayStrings T-728"
  exit 1
fi
if ! rg -q 'suggestionResults' "$OBSERVE_MIGRATION" || ! rg -q 'T-733' "$OBSERVE_MIGRATION"; then
  echo "ADDRESS_SEARCH_OBSERVE_MIGRATION.md must cite LiveAddressSearchClient suggestionResults T-733"
  exit 1
fi
if ! rg -q 'fromMapItems' "$OBSERVE_MIGRATION" || ! rg -q 'T-734' "$OBSERVE_MIGRATION"; then
  echo "ADDRESS_SEARCH_OBSERVE_MIGRATION.md must cite AddressSearchResult.fromMapItems T-734"
  exit 1
fi
if ! rg -q 'addressSearchRequest' "$OBSERVE_MIGRATION" || ! rg -q 'T-737' "$OBSERVE_MIGRATION"; then
  echo "ADDRESS_SEARCH_OBSERVE_MIGRATION.md must cite addressSearchRequest T-737"
  exit 1
fi

DELEGATE_SPIKE="$ARCH/DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md"
if [[ ! -f "$DELEGATE_SPIKE" ]] || ! rg -q 'rank \*\*1\*\*' "$DELEGATE_SPIKE" || ! rg -q 'P-005' "$DELEGATE_SPIKE"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md must document P-005 rank 1 lever (T-724)"
  exit 1
fi
if ! rg -q 'T-717' "$DELEGATE_SPIKE"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md must cite T-717 push closure (T-724)"
  exit 1
fi

if ! rg -q 'T-737' "$DELEGATE_SPIKE" || ! rg -q 'T-733' "$DELEGATE_SPIKE"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE must cite P-005 code prep T-733/T-737 (T-743)"
  exit 1
fi

HOST_INTEGRATION="$ARCH/PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md"
if [[ ! -f "$HOST_INTEGRATION" ]] || ! rg -q 'T-717' "$HOST_INTEGRATION" || ! rg -q 'ExampleNotificationCenterDelegate' "$HOST_INTEGRATION"; then
  echo "PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION.md must document P-004 closure T-717"
  exit 1
fi

for entry in "${required_resolved[@]}"; do
  id="${entry%%:*}"
  doc="${entry#*:}"
  if ! grep -q "$id" "$GATES"; then
    echo "PRODUCT_GATES.md must list resolved gate $id"
    exit 1
  fi
  if [[ ! -f "$ARCH/$doc" ]]; then
    echo "Missing SSOT $ARCH/$doc for resolved $id"
    exit 1
  fi
  if [[ "$id" == "P-001" ]]; then
    if ! rg -q 'audit_dependency_client_shapes' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must reference audit_dependency_client_shapes.sh"
      exit 1
    fi
    if ! rg -q 'audit_product_gates' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must reference audit_product_gates.sh"
      exit 1
    fi
    if ! rg -q 'audit_dependency_layout' "$ARCH/$doc"; then
      echo "ADDRESS_SEARCH_CLIENT.md must reference audit_dependency_layout.sh (P-001 layout; T-189)"
      exit 1
    fi
  fi
done

EXAMPLE_APP="$ROOT/Example/App.swift"
EXAMPLE_HOST="$ROOT/Example/Helpers/ExampleAppDelegate.swift"
if [[ ! -f "$EXAMPLE_APP" ]]; then
  echo "Missing Example/App.swift"
  exit 1
fi
if [[ ! -f "$EXAMPLE_HOST" ]]; then
  echo "Missing Example/Helpers/ExampleAppDelegate.swift (P-004 T-713)"
  exit 1
fi
if ! rg -q 'ExampleNotificationCenterDelegate' "$EXAMPLE_HOST" || ! rg -qF 'PushNotificationCenterRouting.openedAppSnapshot' "$EXAMPLE_HOST"; then
  echo "Example host delegate must route via PushNotificationCenterRouting (P-004 T-713)"
  exit 1
fi
if ! rg -q 'PhaseForwarderAppDelegate' "$EXAMPLE_HOST"; then
  echo "Example must use PhaseForwarderAppDelegate (P-004 T-713)"
  exit 1
fi

EXAMPLE_ADDRESS="$ROOT/Example/Views/AddressForm/AddressFormReducer.swift"
if [[ ! -f "$EXAMPLE_ADDRESS" ]] || ! rg -q '\.observe\(' "$EXAMPLE_ADDRESS"; then
  echo "AddressFormReducer must call addressSearch.observe (P-005 baseline)"
  exit 1
fi
if ! rg -q 'updateQuery\(' "$EXAMPLE_ADDRESS"; then
  echo "AddressFormReducer must call addressSearch.updateQuery (P-005 baseline)"
  exit 1
fi

echo "Product gates audit passed (${#required_pending[@]} pending, ${#required_resolved[@]} resolved)."