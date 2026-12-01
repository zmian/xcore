#!/usr/bin/env bash
# REGISTRY_CATALOG.md inventory budgets match GOVERNANCE_METRICS.md and live inventories.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CATALOG="$ROOT/docs/architecture/REGISTRY_CATALOG.md"
METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
ENTROPY="$ROOT/docs/architecture/ENTROPY_INVENTORY.md"
CONCURRENCY="$ROOT/docs/architecture/CONCURRENCY_INVENTORY.md"
UNCHECKED="$ROOT/docs/architecture/UNCHECKED_SENDABLE_INVENTORY.md"
INDEX="$ROOT/docs/architecture/AUDIT_INDEX.md"

metric_value() {
  awk -F'|' -v lbl="$1" 'index($2, lbl) > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS"
}

entropy_catalog="$(awk -F'|' '/ENTROPY_INVENTORY/ {gsub(/^ +| +$/, "", $3); print $3; exit}' "$CATALOG" | rg -o '^[0-9]+' || true)"
warning_metric="$(metric_value '#warning in Sources/Xcore')"
entropy_total="$(rg -o 'Total: [0-9]+' "$ENTROPY" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$entropy_catalog" || -z "$warning_metric" || -z "$entropy_total" ]]; then
  echo "Could not read #warning budgets from catalog, metrics, or ENTROPY_INVENTORY"
  exit 1
fi

if [[ "$entropy_catalog" != "$warning_metric" || "$entropy_catalog" != "$entropy_total" ]]; then
  echo "REGISTRY_CATALOG #warning: catalog $entropy_catalog, metrics $warning_metric, ENTROPY $entropy_total"
  exit 1
fi

concurrency_catalog="$(awk -F'|' '/CONCURRENCY_INVENTORY/ {gsub(/^ +| +$/, "", $3); print $3; exit}' "$CATALOG" | rg -o '^[0-9]+' || true)"
concurrency_metric="$(metric_value 'nonisolated(unsafe) in Sources/Xcore')"
concurrency_total="$(rg -o 'Total: [0-9]+' "$CONCURRENCY" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$concurrency_catalog" || -z "$concurrency_metric" || -z "$concurrency_total" ]]; then
  echo "Could not read concurrency budgets from catalog, metrics, or CONCURRENCY_INVENTORY"
  exit 1
fi

if [[ "$concurrency_catalog" != "$concurrency_metric" || "$concurrency_catalog" != "$concurrency_total" ]]; then
  echo "REGISTRY_CATALOG concurrency: catalog $concurrency_catalog, metrics $concurrency_metric, CONCURRENCY $concurrency_total"
  exit 1
fi

unchecked_catalog="$(awk -F'|' '/UNCHECKED_SENDABLE_INVENTORY/ {gsub(/^ +| +$/, "", $3); print $3; exit}' "$CATALOG" | rg -o '^[0-9]+' || true)"
unchecked_metric="$(metric_value '@unchecked Sendable in Sources/Xcore')"
unchecked_total="$(rg -o 'Total: [0-9]+' "$UNCHECKED" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$unchecked_catalog" || -z "$unchecked_metric" || -z "$unchecked_total" ]]; then
  echo "Could not read @unchecked Sendable budgets from catalog, metrics, or UNCHECKED_SENDABLE_INVENTORY"
  exit 1
fi

if [[ "$unchecked_catalog" != "$unchecked_metric" || "$unchecked_catalog" != "$unchecked_total" ]]; then
  echo "REGISTRY_CATALOG @unchecked Sendable: catalog $unchecked_catalog, metrics $unchecked_metric, UNCHECKED $unchecked_total"
  exit 1
fi

if ! rg -q 'T-439' "$CATALOG" || ! rg -q 'Enforced site inventories' "$UNCHECKED"; then
  echo "UNCHECKED_SENDABLE_INVENTORY site buckets must be cataloged (T-441)"
  exit 1
fi

if ! rg -q 'UNCHECKED_SENDABLE_CI_EVIDENCE\.md' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must list UNCHECKED_SENDABLE_CI_EVIDENCE.md (ADR 0009)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$CATALOG" || ! rg -q 'T-737' "$CATALOG" || ! rg -q 'T-733' "$CATALOG"; then
  echo "REGISTRY_CATALOG must cite P-005 observe migration prep T-733/T-737 (T-745)"
  exit 1
fi

if ! rg -q 'T-748' "$CATALOG" || ! rg -q 'T-764' "$CATALOG" || ! rg -q '15954855' "$CATALOG" || ! rg -q 'T-752' "$CATALOG"; then
  echo "REGISTRY_CATALOG must cite macOS proof T-764 and gh verification T-752 (T-757)"
  exit 1
fi

ADR_INDEX="$ROOT/docs/architecture/adr/README.md"
ADR_0010="$ROOT/docs/architecture/adr/0010-platform-live-delegates.md"
if [[ ! -f "$ADR_0010" ]]; then
  echo "Missing adr/0010-platform-live-delegates.md (T-287)"
  exit 1
fi

ADR_0011="$ROOT/docs/architecture/adr/0011-pond-codable-storage.md"
if [[ ! -f "$ADR_0011" ]]; then
  echo "Missing adr/0011-pond-codable-storage.md (T-336)"
  exit 1
fi

if ! rg -q '0010-platform-live-delegates' "$ADR_INDEX"; then
  echo "adr/README.md must list ADR 0010 (T-287)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$ADR_INDEX" || ! rg -q 'T-597' "$ADR_INDEX"; then
  echo "adr/README must document +LiveDelegate file split T-597 (T-602)"
  exit 1
fi

if ! rg -q 'LiveEngine' "$ADR_INDEX" || ! rg -q 'T-611' "$ADR_INDEX"; then
  echo "adr/README must cross-reference +LiveEngine T-611 (T-617)"
  exit 1
fi

if ! rg -q '0011-pond-codable-storage' "$ADR_INDEX"; then
  echo "adr/README.md must list ADR 0011 (T-336)"
  exit 1
fi

ADR_0012="$ROOT/docs/architecture/adr/0012-sendable-event-payloads.md"
if [[ ! -f "$ADR_0012" ]]; then
  echo "Missing adr/0012-sendable-event-payloads.md (T-544)"
  exit 1
fi

if ! rg -q '0012-sendable-event-payloads' "$ADR_INDEX"; then
  echo "adr/README.md must list ADR 0012 (T-544)"
  exit 1
fi

if ! rg -q 'T-546' "$ADR_0012" || ! rg -q 'T-550' "$ADR_0012"; then
  echo "adr/0012-sendable-event-payloads.md must queue slices through T-550 (T-549)"
  exit 1
fi

if ! rg -q 'T-555' "$ADR_0012"; then
  echo "adr/0012-sendable-event-payloads.md must document T-555 push snapshot slice"
  exit 1
fi

if ! rg -q 'T-717' "$ADR_0012"; then
  echo "adr/0012-sendable-event-payloads.md must cite T-717 host completion routing (T-720)"
  exit 1
fi

if rg -q 'Payload redesign options (not implemented)' "$ADR_0012"; then
  echo "ADR 0012 must not claim payload redesign not implemented (T-563)"
  exit 1
fi

if ! rg -q 'dependency track complete' "$ADR_0012"; then
  echo "ADR 0012 must document dependency track closure (T-563)"
  exit 1
fi

ADR_0013="$ROOT/docs/architecture/adr/0013-host-notification-center-delegate.md"
if [[ ! -f "$ADR_0013" ]]; then
  echo "Missing adr/0013-host-notification-center-delegate.md (T-672)"
  exit 1
fi

if ! rg -q '0013-host-notification-center-delegate' "$ADR_INDEX"; then
  echo "adr/README.md must list ADR 0013 (T-672)"
  exit 1
fi

if ! rg -q 'P-004' "$ADR_0013" || ! rg -q 'T-672' "$ADR_0013"; then
  echo "ADR 0013 must document P-004 product gate (T-672)"
  exit 1
fi

if ! rg -q 'T-717' "$ADR_0013" || ! rg -q 'implemented' "$ADR_0013"; then
  echo "ADR 0013 must document T-717 implemented closure (T-723)"
  exit 1
fi
if ! rg -q 'Until \*\*T-717\*\*' "$ADR_0013"; then
  echo "ADR 0013 Context must frame package push delegate as pre-T-717 (T-727)"
  exit 1
fi

if ! rg -q '0013-host-notification-center-delegate' "$ROOT/docs/architecture/DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE must link ADR 0013 (T-672)"
  exit 1
fi

ADR_0014="$ROOT/docs/architecture/adr/0014-address-search-without-completer.md"
if [[ ! -f "$ADR_0014" ]]; then
  echo "Missing adr/0014-address-search-without-completer.md (T-676)"
  exit 1
fi

if ! rg -q '0014-address-search-without-completer' "$ADR_INDEX"; then
  echo "adr/README.md must list ADR 0014 (T-676)"
  exit 1
fi

if ! rg '0014-address-search' "$ADR_INDEX" | rg -q 'T-733' || ! rg '0014-address-search' "$ADR_INDEX" | rg -q 'T-737'; then
  echo "adr/README must cite P-005 prep T-733/T-737 on ADR 0014 row (T-749)"
  exit 1
fi

if ! rg -q 'P-005' "$ADR_0014" || ! rg -q 'T-676' "$ADR_0014"; then
  echo "ADR 0014 must document P-005 product gate (T-676)"
  exit 1
fi
if rg -q 'second dependency' "$ADR_0014"; then
  echo "ADR 0014 must not cite second dependency site post T-717 (T-727)"
  exit 1
fi
if ! rg -q 'sole remaining' "$ADR_0014"; then
  echo "ADR 0014 must cite sole remaining dependency @unchecked site (T-727)"
  exit 1
fi
if ! rg -q 'T-733' "$ADR_0014" || ! rg -q 'suggestionResults' "$ADR_0014"; then
  echo "ADR 0014 must document P-005 code prep T-733 (T-736)"
  exit 1
fi
if ! rg -q 'T-737' "$ADR_0014" || ! rg -q 'addressSearchRequest' "$ADR_0014"; then
  echo "ADR 0014 must document P-005 code prep T-737 addressSearchRequest (T-739)"
  exit 1
fi

if ! rg -q '0014-address-search-without-completer' "$ROOT/docs/architecture/DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE must link ADR 0014 (T-676)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION' "$ROOT/docs/architecture/DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE must link host integration SSOT (T-687)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$ROOT/docs/architecture/DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE must link observe migration SSOT (T-687)"
  exit 1
fi

DELEGATE_SPIKE_DOC="$ROOT/docs/architecture/DEPENDENCY_PLATFORM_DELEGATE_SPIKE.md"
if ! rg -q 'T-737' "$DELEGATE_SPIKE_DOC" || ! rg -q 'T-733' "$DELEGATE_SPIKE_DOC"; then
  echo "DEPENDENCY_PLATFORM_DELEGATE_SPIKE must cite P-005 code prep T-733/T-737 (T-743)"
  exit 1
fi

if ! rg -q 'T-366–T-391' "$ADR_INDEX" || ! rg -q '0002 vs 0004' "$ADR_INDEX"; then
  echo "adr/README.md must document ADR 0002 vs 0004 routing (T-395)"
  exit 1
fi

if ! rg -q 'T-446' "$ADR_INDEX" || ! rg -q '0008-product-gates' "$ADR_INDEX"; then
  echo "adr/README.md must cite ADR 0008 Sendable T-446 (T-484)"
  exit 1
fi

if ! rg -q 'audit_unchecked_sendable_ci_holds' "$ADR_0010"; then
  echo "ADR 0010 must reference audit_unchecked_sendable_ci_holds.sh"
  exit 1
fi

SUMMARY="$ROOT/docs/architecture/GOVERNANCE_SUMMARY.md"
ARCH_MAP="$ROOT/docs/architecture/ARCHITECTURE_MAP.md"
AGENTS="$ROOT/AGENTS.md"

if ! rg -q 'audit_ci_test_policy' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference audit_ci_test_policy.sh (Theme reset in TEST_CI_POLICY)"
  exit 1
fi

if ! rg -q 'audit_governance_metrics' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference audit_governance_metrics.sh (CI test budgets)"
  exit 1
fi

if ! rg -q 'audit_dependency_layout' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference audit_dependency_layout.sh (dependency live layout)"
  exit 1
fi

if ! rg -q '0010 \+' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must document ADR 0010 platform delegates (T-290)"
  exit 1
fi

if ! rg -q 'live wiring|Live wiring' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must mention dependency live wiring SSOT (T-181)"
  exit 1
fi

composite_rule_count="$(rg -c 'composites dedupe by|Composite dedupe by' "$SUMMARY" 2>/dev/null || echo 0)"
if [[ "$composite_rule_count" -ne 1 ]]; then
  echo "GOVERNANCE_SUMMARY.md must have exactly one composite dedupe rules row (T-353); found $composite_rule_count"
  exit 1
fi

if ! rg -q 'T-349–T-354' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite composite task range T-349–T-354 (T-355)"
  exit 1
fi

if ! rg -q 'T-366–T-391' "$SUMMARY" || ! rg -q '0002 vs 0004' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite events vs composites mesh T-366–T-391 (T-397)"
  exit 1
fi

if ! rg -q 'live wiring|host-wired|\+Live' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document dependency live wiring on registry/layout rows (T-181)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_CLIENT_TESTS' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document DEPENDENCY_CLIENT_TESTS (T-206)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_SUPPLEMENTAL_TESTS' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document DEPENDENCY_SUPPLEMENTAL_TESTS.md (T-216)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document EVENTS_CLIENT.md (T-209)"
  exit 1
fi

catalog_events_row=$(rg '\[EVENTS_CLIENT\.md\]' "$CATALOG" | head -1 || true)
if [[ -z "$catalog_events_row" ]] || ! echo "$catalog_events_row" | rg -q 'ADR 0002'; then
  echo "REGISTRY_CATALOG.md EVENTS_CLIENT row must cite ADR 0002 (T-381)"
  exit 1
fi

if ! awk '/DEPENDENCY_REGISTRY\.md/,/\|/' "$CATALOG" | head -1 | rg -q 'T-366'; then
  echo "REGISTRY_CATALOG.md DEPENDENCY_REGISTRY row must cite T-366 composite boundary (T-369)"
  exit 1
fi

APP_PHASE="$ROOT/docs/architecture/APP_PHASE_CLIENT.md"
if ! rg -q 'COMPOSITE_REGISTRATION' "$APP_PHASE" || ! rg -q 'T-349–T-354' "$APP_PHASE"; then
  echo "APP_PHASE_CLIENT.md must link composite policy T-349–T-354 (T-369)"
  exit 1
fi

if ! rg -q '0012-sendable-event-payloads' "$APP_PHASE"; then
  echo "APP_PHASE_CLIENT.md must link ADR 0012 Sendable payloads (T-544)"
  exit 1
fi

if ! rg -q 'T-589' "$APP_PHASE"; then
  echo "APP_PHASE_CLIENT.md must cite product-gate doc mesh T-589 (T-594)"
  exit 1
fi

if ! rg -q 'ROOT_DEPENDENCY_CLIENTS' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document ROOT_DEPENDENCY_CLIENTS.md (T-212)"
  exit 1
fi

if ! rg -q 'HOST_WIRED_DEPENDENCY_CLIENTS' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document HOST_WIRED_DEPENDENCY_CLIENTS.md (T-213)"
  exit 1
fi

if ! rg -q 'VARIANT_SPLIT_CLIENTS' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document VARIANT_SPLIT_CLIENTS.md (T-217)"
  exit 1
fi

if ! rg -q 'LEGACY_DEPENDENCY_FOLDER_SUFFIX' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document LEGACY_DEPENDENCY_FOLDER_SUFFIX.md (T-219)"
  exit 1
fi

LIVE_WIRING="$ROOT/docs/architecture/DEPENDENCY_LIVE_WIRING.md"
if ! rg -q 'T-717' "$LIVE_WIRING" || ! rg -q 'LivePushNotificationsCenterDelegate' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING.md must document push T-717 closure and removed delegate (T-718)"
  exit 1
fi

if ! rg -q 'LiveAddressSearchCompleterDelegate' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING.md must document address completer delegate (T-285)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$LIVE_WIRING" || ! rg -q 'T-737' "$LIVE_WIRING" || ! rg -q 'T-733' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must cite P-005 prep T-733/T-737 observe migration (T-742)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$LIVE_WIRING" || ! rg -q 'T-439' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must cite package buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'T-578' "$LIVE_WIRING" || ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must cite per-key delegate mesh T-578 (T-584)"
  exit 1
fi

DEP_UNCHECKED="$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"
if [[ ! -f "$DEP_UNCHECKED" ]] || ! rg -q 'PushNotificationResponseSnapshot' "$DEP_UNCHECKED" || ! rg -q 'LiveAudioClient' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must map live Sendable / @unchecked sites (T-304)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_UNCHECKED_SENDABLE' "$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"; then
  echo "DEPENDENCY_REGISTRY.md must link DEPENDENCY_UNCHECKED_SENDABLE.md (T-304)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_UNCHECKED_SENDABLE' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document DEPENDENCY_UNCHECKED_SENDABLE.md (T-304)"
  exit 1
fi

if ! rg -q 'audit_dependency_unchecked_sendable_sites' "$DEP_UNCHECKED" || ! rg -q 'T-422' "$CATALOG"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE site inventory must be cataloged (T-423)"
  exit 1
fi

if ! rg -q 'Budget \*\*7\*\*' "$DEP_UNCHECKED" || ! rg -q 'T-534' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE must cite budget 7 and closed Pond track (T-717)"
  exit 1
fi

if ! rg -q 'Remaining \*\*7\*\*' "$DEP_UNCHECKED" || ! rg -q 'T-717' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE must cite Remaining 7 package annotations (T-717)"
  exit 1
fi

if rg -q 'Remaining \*\*14\*\*' "$DEP_UNCHECKED" || rg -q 'Budget \*\*14\*\*' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE must not cite stale Sendable budget 14 (T-647)"
  exit 1
fi

if ! rg -q 'T-607' "$DEP_UNCHECKED" || ! rg -q 'T-608' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE must cite T-607 pivot and E-011 T-608 (T-610)"
  exit 1
fi

if ! rg -q 'T-608' "$CATALOG" || ! rg -q 'E-011' "$CATALOG"; then
  echo "REGISTRY_CATALOG must cite AUDIO_PLAYER E-011 design queue T-608 (T-610)"
  exit 1
fi

DEP_REG="$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"

if ! rg -q 'T-578' "$DEP_REG" || ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$DEP_REG"; then
  echo "DEPENDENCY_REGISTRY.md must cite per-key delegate mesh T-578 (T-582)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$DEP_REG" || ! rg -q 'T-597' "$DEP_REG"; then
  echo "DEPENDENCY_REGISTRY.md must document +LiveDelegate T-597 (T-605)"
  exit 1
fi

if ! rg -q 'LiveEngine' "$DEP_REG" || ! rg -q 'T-611' "$DEP_REG"; then
  echo "DEPENDENCY_REGISTRY.md must document +LiveEngine T-611 (T-617)"
  exit 1
fi

if ! rg -q 'T-717' "$DEP_REG" || ! rg -q 'PushNotificationCenterRouting' "$DEP_REG"; then
  echo "DEPENDENCY_REGISTRY.md must document push P-004 closure T-717 (T-705)"
  exit 1
fi

if ! rg -q 'T-702' "$DEP_REG" || ! rg -qF 'from(completions:' "$ROOT/docs/architecture/ADDRESS_SEARCH_CLIENT.md"; then
  echo "DEPENDENCY_REGISTRY must cite address observe mapping T-702 (T-705)"
  exit 1
fi
if ! rg -q 'T-728' "$DEP_REG" || ! rg -qF 'fromCompletionDisplayStrings' "$ROOT/docs/architecture/DEPENDENCY_SUPPLEMENTAL_TESTS.md"; then
  echo "DEPENDENCY_REGISTRY must cite address mapper T-728 supplemental tests (T-729)"
  exit 1
fi
if ! rg -q 'T-737' "$DEP_REG" || ! rg -q 'addressSearchRequest' "$DEP_REG"; then
  echo "DEPENDENCY_REGISTRY must cite address request SSOT T-737 (T-740)"
  exit 1
fi

if ! rg -q 'T-578' "$CATALOG" || ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must cite delegate mesh T-578 (T-583)"
  exit 1
fi

for doc in "$CATALOG" "$DEP_REG" "$INDEX"; do
  if rg -q 'DEPENDENCY_UNCHECKED_SENDABLE.*\*\*5\*\*' "$doc" 2>/dev/null; then
    echo "Registry docs must cite 3 dependency @unchecked sites post T-550/T-555 (T-566)"
    exit 1
  fi
  if rg -q 'DEPENDENCY_UNCHECKED_SENDABLE.*\*\*3\*\*' "$doc" 2>/dev/null; then
    echo "Registry docs must cite 2 dependency @unchecked sites post T-627 (T-631)"
    exit 1
  fi
  if rg -q 'DEPENDENCY_UNCHECKED_SENDABLE.*\*\*2\*\*' "$doc" 2>/dev/null; then
    echo "Registry docs must cite 1 dependency @unchecked site post T-717 (T-718)"
    exit 1
  fi
done

SENDABLE_ROADMAP="$ROOT/docs/architecture/UNCHECKED_SENDABLE_ROADMAP.md"
if ! rg -q 'T-534' "$SENDABLE_ROADMAP" || ! rg -q 'T-517' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite closed Pond track T-517–T-534 (T-540)"
  exit 1
fi

if ! rg -q 'T-546–T-563' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite closed ADR 0012 track T-546–T-563 (T-564)"
  exit 1
fi

if ! rg -q 'T-574–T-575' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite closed ADR 0012 encode track T-574–T-575 (T-576)"
  exit 1
fi

if ! rg -q 'T-597–T-603' "$SENDABLE_ROADMAP" || ! rg -q 'audit_dependency_layout' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite closed +LiveDelegate split T-597–T-603 (T-603)"
  exit 1
fi

sendable_gate_row=$(rg '^\| Sendable reductions vs product gates \|' "$ENTROPY" || true)
if [[ -z "$sendable_gate_row" ]] || ! echo "$sendable_gate_row" | rg -q 'T-546–T-563'; then
  echo "ENTROPY sendable/product gate row must cite ADR 0012 closure T-546–T-563 (T-564)"
  exit 1
fi

if ! rg -q 'UNCHECKED_SENDABLE_SSOT_MESH' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document UNCHECKED_SENDABLE_SSOT_MESH.md (T-307)"
  exit 1
fi

if ! rg -q 'PushNotificationCenterRouting' "$LIVE_WIRING" || ! rg -q 'T-673' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must document PushNotificationCenterRouting (T-673)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LIVE_WIRING' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document DEPENDENCY_LIVE_WIRING.md (T-265)"
  exit 1
fi

if ! rg -q 'CACHE_COMPONENT' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document CACHE_COMPONENT.md (T-297)"
  exit 1
fi

for spike_doc in \
  CACHE_COMPONENT.md \
  COMBINE_COMPONENT.md \
  VALIDATION_COMPONENT.md \
  POPUP_COMPONENT.md \
  FORMATTER_CODING_FORMAT_STYLE.md \
  POND_STORAGE.md; do
  spike_path="$ROOT/docs/architecture/$spike_doc"
  if [[ ! -f "$spike_path" ]]; then
    echo "Missing $spike_doc (T-572)"
    exit 1
  fi
  if ! rg -q '1\+5\+1' "$spike_path" || ! rg -q 'T-439' "$spike_path"; then
    echo "$spike_doc must cite package buckets T-439 1\+5\+1 (T-660)"
    exit 1
  fi
done

cache_spike="$ROOT/docs/architecture/CACHE_COMPONENT.md"
if ! rg -q 'T-652' "$cache_spike" || ! rg -q 'T-654' "$cache_spike"; then
  echo "CACHE_COMPONENT.md must cite T-652/T-654 decouple (T-654)"
  exit 1
fi

if ! rg -q 'budgets \*\*0\*\*' "$cache_spike"; then
  echo "CACHE_COMPONENT.md must cite 0 production Cache sites (T-654)"
  exit 1
fi

if ! rg -q 'T-652' "$ENTROPY" || ! rg -q 'ImageMemoryCache' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must cite FormatterCache/ImageMemoryCache T-652/T-654 (T-654)"
  exit 1
fi

if ! rg -q 'T-654' "$ROOT/docs/architecture/UNCHECKED_SENDABLE_ROADMAP.md"; then
  echo "UNCHECKED_SENDABLE_ROADMAP.md must cite T-654 in component spike queue (T-654)"
  exit 1
fi

if ! rg -q 'VALIDATION_COMPONENT' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document VALIDATION_COMPONENT.md (T-298)"
  exit 1
fi

for component_doc in COMBINE_COMPONENT POPUP_COMPONENT FORMATTER_CODING_FORMAT_STYLE THEME_COMPONENT ANALYTICS_COMPONENT FEATURE_FLAG_COMPONENT UIImage_COMPONENT COMPOSITE_SSOT_MESH DATA_STATUS_COMPONENT MONEY_COMPONENT APP_ERROR_COMPONENT ASSETS_COMPONENT CONCURRENCY_COMPONENT CONFIGURATION_COMPONENT ENCODING_COMPONENT TRANSFORMER_COMPONENT HUD_COMPONENT SWIZZLE_COMPONENT ENVIRONMENT_COMPONENT SHEETS_COMPONENT WEBVIEW_COMPONENT DEVICE_COMPONENT LIST_COMPONENT BUTTON_COMPONENT PAGEVIEW_COMPONENT LABEL_COMPONENT TOGGLE_COMPONENT READERS_COMPONENT DYNAMIC_TEXTFIELD_COMPONENT LABELED_CONTENT_COMPONENT PROGRESSVIEW_STYLE_COMPONENT COVER_VIEWS_COMPONENT INTERNAL_VIEWS_COMPONENT SHAPES_COMPONENT TOOLBAR_CONTENT_COMPONENT; do
  if ! rg -q "$component_doc" "$CATALOG"; then
    echo "REGISTRY_CATALOG.md must document ${component_doc}.md (T-299–T-312)"
    exit 1
  fi
done

if ! rg -q 'SESSION_COUNTER_POND_STORAGE' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document SESSION_COUNTER_POND_STORAGE.md (T-220)"
  exit 1
fi

POND_DOC="$ROOT/docs/architecture/POND_STORAGE.md"

if ! rg -q '0011-pond-codable-storage' "$POND_DOC"; then
  echo "POND_STORAGE.md must link ADR 0011 (T-336)"
  exit 1
fi
if [[ ! -f "$POND_DOC" ]] || ! rg -q 'UserDefaultsPond' "$POND_DOC" || ! rg -q 'E-002' "$POND_DOC"; then
  echo "POND_STORAGE.md must document UserDefaultsPond / E-002 (T-302)"
  exit 1
fi

if ! rg -q 'E-002b' "$POND_DOC" || ! rg -q 'T-643' "$POND_DOC"; then
  echo "POND_STORAGE.md must document E-002b closed T-643 (T-650)"
  exit 1
fi

if ! rg -q 'SENDABLE_PRIMITIVES' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document SENDABLE_PRIMITIVES.md (T-303)"
  exit 1
fi

PRIMITIVES_DOC="$ROOT/docs/architecture/SENDABLE_PRIMITIVES.md"
if ! rg -q 'audit_sendable_primitives_sites' "$PRIMITIVES_DOC" || ! rg -q 'T-425' "$CATALOG"; then
  echo "SENDABLE_PRIMITIVES site inventory must be cataloged (T-426)"
  exit 1
fi

if ! rg -q 'POND_STORAGE' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document POND_STORAGE.md (T-222)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document COMPOSITE_REGISTRATION.md (T-224)"
  exit 1
fi

if ! rg -q 'T-349–T-354' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must cite composite task range T-349–T-354 (T-357)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must link COMPOSITE_REGISTRATION.md (T-224)"
  exit 1
fi

MESH_COMPONENT="$ROOT/docs/architecture/COMPONENT_DOMAIN_SSOT_MESH.md"
if [[ ! -f "$MESH_COMPONENT" ]] || ! rg -q 'UNCHECKED_SENDABLE_SSOT_MESH' "$MESH_COMPONENT" || ! rg -q 'COMPOSITE_SSOT_MESH' "$MESH_COMPONENT"; then
  echo "COMPONENT_DOMAIN_SSOT_MESH.md must link concurrency/composite meshes (T-313)"
  exit 1
fi

if ! rg -q 'COMPONENT_DOMAIN_SSOT_MESH' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document COMPONENT_DOMAIN_SSOT_MESH.md (T-313)"
  exit 1
fi

MESH_HUB="$ROOT/docs/architecture/GOVERNANCE_SSOT_MESHES.md"
if [[ ! -f "$MESH_HUB" ]] || ! rg -q 'UNCHECKED_SENDABLE_SSOT_MESH' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must list all SSOT meshes (T-315)"
  exit 1
fi

if ! rg -q 'POND_STORAGE' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must list POND_STORAGE.md (T-345)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$MESH_HUB" || ! rg -q 'T-349–T-354' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must link COMPOSITE_REGISTRATION.md and composite range T-349–T-354 (T-355)"
  exit 1
fi

if ! rg -q 'T-400–T-415' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must cite Sendable call-site spikes T-400–T-415 (T-417)"
  exit 1
fi

if ! rg -q 'T-422' "$MESH_HUB" || ! rg -q 'T-425' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must cite Sendable site budgets T-422 and T-425 (T-428)"
  exit 1
fi

if rg -q '\*\*5\*\* dependency `@unchecked`' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must cite 1 dependency @unchecked site (T-717)"
  exit 1
fi

if rg -q '\*\*2\*\* dependency `@unchecked`' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must cite 1 dependency @unchecked site post T-717 (T-718)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$MESH_HUB" || ! rg -q 'T-446' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must list PRODUCT_GATES Sendable routing (T-456)"
  exit 1
fi

if ! rg -q 'T-585' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES PRODUCT_GATES row must cite T-585 (T-587)"
  exit 1
fi

if ! rg -q 'T-588' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES PRODUCT_GATES row must cite T-588 (T-588)"
  exit 1
fi

if ! rg -q 'T-589' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES PRODUCT_GATES row must cite mesh umbrella T-589 (T-591)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$MESH_HUB" || ! rg -q 'T-513' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must list DEPENDENCY_PER_KEY_LIVE_SSOT (T-515)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$MESH_HUB" || ! rg -q 'T-597' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must document +LiveDelegate T-597 (T-605)"
  exit 1
fi

if ! rg -q 'SESSION_COUNTER_POND_STORAGE' "$MESH_HUB" || ! rg -q 'T-520' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must cite Pond review track on per-key row (T-529)"
  exit 1
fi

if ! rg -q 'T-532' "$MESH_HUB" || ! rg -q 'T-534' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must cite closed Pond track through T-534 and supplemental T-532 (T-536)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$MESH_HUB" || ! rg -q 'T-733' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must cite ADDRESS_SEARCH_OBSERVE_MIGRATION T-733 (T-740)"
  exit 1
fi
if ! rg -q 'T-737' "$MESH_HUB" || ! rg -q 'addressSearchRequest' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must cite P-005 prep T-737 addressSearchRequest (T-740)"
  exit 1
fi

if ! rg -q 'T-764' "$MESH_HUB" || ! rg -q 'T-752' "$MESH_HUB" || ! rg -q 'T-757' "$MESH_HUB" || ! rg -q '15954855' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must cite macOS proof chain T-764/T-752/T-757 (T-758)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$AGENTS"; then
  echo "AGENTS.md must reference COMPOSITE_REGISTRATION.md (T-354)"
  exit 1
fi

if ! rg -q '0004-composite-registration' "$AGENTS"; then
  echo "AGENTS.md must reference ADR 0004 composite registration (T-354)"
  exit 1
fi

if ! rg -q 'GOVERNANCE_SSOT_MESHES' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document GOVERNANCE_SSOT_MESHES.md (T-315)"
  exit 1
fi

if ! rg -q 'COMPONENT_INDEXES' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document COMPONENT_INDEXES.md (T-227)"
  exit 1
fi

COMPONENT_HUB="$ROOT/docs/architecture/COMPONENT_INDEXES.md"
if [[ ! -f "$COMPONENT_HUB" ]]; then
  echo "Missing docs/architecture/COMPONENT_INDEXES.md"
  exit 1
fi

for idx in COMPONENT_INDEX SWIFTUI_COMPONENT_INDEX COCOA_COMPONENT_INDEX; do
  if ! rg -q "$idx" "$COMPONENT_HUB"; then
    echo "COMPONENT_INDEXES.md must reference $idx"
    exit 1
  fi
done

if ! rg -q 'COMPONENT_DOMAIN_SSOT_MESH' "$COMPONENT_HUB"; then
  echo "COMPONENT_INDEXES.md must link COMPONENT_DOMAIN_SSOT_MESH.md (T-313)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$COMPONENT_HUB" || ! rg -q 'T-349–T-354' "$COMPONENT_HUB"; then
  echo "COMPONENT_INDEXES.md must link COMPOSITE_REGISTRATION.md and range T-349–T-354 (T-364)"
  exit 1
fi

if awk '/^## Swift \(/,/^## SwiftUI \(/' "$MESH_COMPONENT" | rg -q 'Index only'; then
  echo "COMPONENT_DOMAIN_SSOT_MESH Swift section must not contain index-only domains (T-318)"
  exit 1
fi

if awk '/^## Cocoa \(/,/^## Related meshes/' "$MESH_COMPONENT" | rg -q 'Index only'; then
  echo "COMPONENT_DOMAIN_SSOT_MESH Cocoa section must not contain index-only domains (T-319)"
  exit 1
fi

if awk '/^## SwiftUI \(/,/^## Cocoa \(/' "$MESH_COMPONENT" | rg -q '\*Other'; then
  echo "COMPONENT_DOMAIN_SSOT_MESH SwiftUI section must list every domain explicitly (T-325)"
  exit 1
fi

if ! rg -q 'COMPONENT_INDEXES' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference COMPONENT_INDEXES.md (T-227)"
  exit 1
fi

if ! rg -q 'EXTENSION_INDEXES' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document EXTENSION_INDEXES.md (T-229)"
  exit 1
fi

EXTENSION_HUB="$ROOT/docs/architecture/EXTENSION_INDEXES.md"
if [[ ! -f "$EXTENSION_HUB" ]]; then
  echo "Missing docs/architecture/EXTENSION_INDEXES.md"
  exit 1
fi

for idx in EXTENSIONS_INDEX SWIFTUI_EXTENSIONS_INDEX COCOA_EXTENSIONS_INDEX; do
  if ! rg -q "$idx" "$EXTENSION_HUB"; then
    echo "EXTENSION_INDEXES.md must reference $idx"
    exit 1
  fi
done

if ! rg -q 'LAYER_IMPORTS' "$EXTENSION_HUB"; then
  echo "EXTENSION_INDEXES.md must link LAYER_IMPORTS.md"
  exit 1
fi

if ! rg -q 'FORMATTER_CODING_FORMAT_STYLE' "$EXTENSION_HUB"; then
  echo "EXTENSION_INDEXES.md must link FORMATTER_CODING_FORMAT_STYLE.md (T-301)"
  exit 1
fi

if ! rg -q 'EXTENSION_SSOT_MESHES' "$EXTENSION_HUB"; then
  echo "EXTENSION_INDEXES.md must link EXTENSION_SSOT_MESHES.md (T-328)"
  exit 1
fi

if ! rg -q 'EXTENSION_INDEXES' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference EXTENSION_INDEXES.md (T-229)"
  exit 1
fi

if ! rg -q 'EXTENSION_SSOT_MESHES' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference EXTENSION_SSOT_MESHES.md (T-330)"
  exit 1
fi

if ! rg -q 'COMPONENT_DOMAIN_SSOT_MESH' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference COMPONENT_DOMAIN_SSOT_MESH.md (T-330)"
  exit 1
fi

if ! rg -q 'ENTROPY_INVENTORY' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference ENTROPY_INVENTORY.md (T-330)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$ARCH_MAP" || ! rg -q 'T-737' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP must cite P-005 observe migration T-737 (T-749)"
  exit 1
fi

if ! rg -q 'T-764' "$ARCH_MAP" || ! rg -q 'T-752' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP must cite macOS proof T-764/T-752 (T-759)"
  exit 1
fi

if ! rg -q 'FOUNDATION_INDEXES' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document FOUNDATION_INDEXES.md (T-231)"
  exit 1
fi

FOUNDATION_HUB="$ROOT/docs/architecture/FOUNDATION_INDEXES.md"
if [[ ! -f "$FOUNDATION_HUB" ]]; then
  echo "Missing docs/architecture/FOUNDATION_INDEXES.md"
  exit 1
fi

for idx in HELPERS_INDEX SWIFT_PROTOCOLS_INDEX SWIFT_PROPERTY_WRAPPERS_INDEX; do
  if ! rg -q "$idx" "$FOUNDATION_HUB"; then
    echo "FOUNDATION_INDEXES.md must reference $idx"
    exit 1
  fi
done

if ! rg -q 'SENDABLE_PRIMITIVES' "$FOUNDATION_HUB"; then
  echo "FOUNDATION_INDEXES.md must link SENDABLE_PRIMITIVES.md (T-303)"
  exit 1
fi

if ! rg -q 'T-425' "$FOUNDATION_HUB" || ! rg -q 'audit_sendable_primitives_sites' "$FOUNDATION_HUB"; then
  echo "FOUNDATION_INDEXES.md must cite primitive site audit (T-433)"
  exit 1
fi

if ! rg -q 'FATAL_ERROR_HELPERS' "$FOUNDATION_HUB"; then
  echo "FOUNDATION_INDEXES.md must link FATAL_ERROR_HELPERS.md (T-333)"
  exit 1
fi

if ! rg -q 'FATAL_ERROR_HELPERS' "$ROOT/docs/architecture/POND_STORAGE.md"; then
  echo "POND_STORAGE.md must link FATAL_ERROR_HELPERS.md (T-333)"
  exit 1
fi

if ! rg -q 'PondCodableStorage' "$POND_DOC"; then
  echo "POND_STORAGE.md must document PondCodableStorage (T-334)"
  exit 1
fi

if ! rg -q 'readValue' "$POND_DOC"; then
  echo "POND_STORAGE.md must document PondCodableStorage.readValue (T-335)"
  exit 1
fi

if ! rg -q 'applyWrite' "$POND_DOC"; then
  echo "POND_STORAGE.md must document PondCodableStorage.applyWrite (T-341)"
  exit 1
fi

if ! rg -q 'applyWriteTrappingSaveErrors' "$POND_DOC"; then
  echo "POND_STORAGE.md must document applyWriteTrappingSaveErrors (T-343)"
  exit 1
fi

if ! rg -q 'Variant file contract' "$POND_DOC"; then
  echo "POND_STORAGE.md must document variant file contract (T-345)"
  exit 1
fi

if ! rg -q 'JSONEncoder' "$POND_DOC"; then
  echo "POND_STORAGE.md must forbid JSONEncoder/JSONDecoder in variants (T-346)"
  exit 1
fi

for pond_mesh_doc in "$SUMMARY" "$CATALOG" "$ADR_INDEX" "$ADR_0011"; do
  if ! rg -q 'T-334–T-346' "$pond_mesh_doc"; then
    echo "$(basename "$pond_mesh_doc") must reference Pond Codable task range T-334–T-346 (T-347)"
    exit 1
  fi
done

POND_CODABLE="$ROOT/Sources/Xcore/SwiftUI/Components/Pond/Pond+CodableStorage.swift"
if [[ ! -f "$POND_CODABLE" ]]; then
  echo "Missing Pond+CodableStorage.swift (T-334)"
  exit 1
fi

in_memory_variant="$ROOT/Sources/Xcore/SwiftUI/Components/Pond/Variants/Pond+InMemory.swift"
if ! rg -q 'PondCodableStorage.applyWrite' "$in_memory_variant"; then
  echo "Pond+InMemory.swift must use PondCodableStorage.applyWrite (T-341)"
  exit 1
fi

for trapped_variant in Pond+UserDefaults Pond+Keychain; do
  trapped_path="$ROOT/Sources/Xcore/SwiftUI/Components/Pond/Variants/${trapped_variant}.swift"
  if ! rg -q 'applyWriteTrappingSaveErrors' "$trapped_path"; then
    echo "${trapped_variant}.swift must use applyWriteTrappingSaveErrors (T-343)"
    exit 1
  fi
  if rg -q 'debugTrapOnSaveErrorIfNeeded' "$trapped_path"; then
    echo "${trapped_variant}.swift must not call debugTrapOnSaveErrorIfNeeded (T-343)"
    exit 1
  fi
  if rg -q 'PondCodableStorage\.applyWrite' "$trapped_path"; then
    echo "${trapped_variant}.swift must not call PondCodableStorage.applyWrite directly (T-343)"
    exit 1
  fi
done

if ! rg -q 'applyWriteTrappingSaveErrors' "$POND_CODABLE"; then
  echo "Pond+CodableStorage.swift must define applyWriteTrappingSaveErrors (T-343)"
  exit 1
fi

for pond_variant in Pond+InMemory Pond+UserDefaults Pond+Keychain; do
  variant_path="$ROOT/Sources/Xcore/SwiftUI/Components/Pond/Variants/${pond_variant}.swift"
  if rg -q 'PondCodableStorage\.writePayload' "$variant_path"; then
    echo "${pond_variant}.swift must not call writePayload directly (T-341)"
    exit 1
  fi
  if ! rg -q 'PondCodableStorage.readValue' "$variant_path"; then
    echo "${pond_variant}.swift must use PondCodableStorage.readValue (T-335)"
    exit 1
  fi
  if rg -q 'storesDataDirectly' "$variant_path"; then
    echo "${pond_variant}.swift must not call storesDataDirectly (T-342; use readValue only)"
    exit 1
  fi
  if rg -q 'is Data\.Type' "$variant_path"; then
    echo "${pond_variant}.swift must not duplicate Data type checks (T-339)"
    exit 1
  fi
  if rg -q 'JSONEncoder|JSONDecoder' "$variant_path"; then
    echo "${pond_variant}.swift must not use JSONEncoder/JSONDecoder (T-346; POND_STORAGE variant contract)"
    exit 1
  fi
done

if ! rg -q 'FOUNDATION_INDEXES' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference FOUNDATION_INDEXES.md (T-231)"
  exit 1
fi

if ! rg -q 'COMPONENT_INDEXES' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference COMPONENT_INDEXES.md (T-230)"
  exit 1
fi

if ! rg -q 'EXTENSION_INDEXES' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference EXTENSION_INDEXES.md (T-230)"
  exit 1
fi

if ! rg -q 'FOUNDATION_INDEXES' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference FOUNDATION_INDEXES.md (T-231)"
  exit 1
fi

LAYOUT_ROUTER="$ROOT/docs/architecture/LAYOUT_INDEXES.md"
if [[ ! -f "$LAYOUT_ROUTER" ]]; then
  echo "Missing docs/architecture/LAYOUT_INDEXES.md"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document LAYOUT_INDEXES.md (T-232)"
  exit 1
fi

if ! rg -q 'T-366–T-391' "$CATALOG" || ! rg -q 'ADR 0002 vs 0004' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document events vs composites mesh T-366–T-391 (T-393)"
  exit 1
fi

for hub in COMPONENT_INDEXES EXTENSION_INDEXES FOUNDATION_INDEXES DEPENDENCY_REGISTRY LAYER_IMPORTS; do
  if ! rg -q "$hub" "$LAYOUT_ROUTER"; then
    echo "LAYOUT_INDEXES.md must reference $hub"
    exit 1
  fi
done

if ! rg -q 'LAYOUT_INDEXES' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference LAYOUT_INDEXES.md (T-232)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$AGENTS"; then
  echo "AGENTS.md must reference LAYOUT_INDEXES.md (T-232)"
  exit 1
fi

if ! rg -q 'EXTENSION_INDEXES' "$AGENTS"; then
  echo "AGENTS.md must reference EXTENSION_INDEXES.md (T-232)"
  exit 1
fi

if ! rg -q 'FOUNDATION_INDEXES' "$AGENTS"; then
  echo "AGENTS.md must reference FOUNDATION_INDEXES.md (T-232)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference COMPOSITE_REGISTRATION.md"
  exit 1
fi

if ! rg -q 'T-349–T-354' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must cite composite task range T-349–T-354 (T-360)"
  exit 1
fi

if ! rg -q 'T-349–T-354' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must cite composite task range T-349–T-354 (T-360)"
  exit 1
fi

if ! rg -q 'COCOA_SUPPORTING_INDEX' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference COCOA_SUPPORTING_INDEX.md (T-234)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference PRODUCT_GATES.md (T-235)"
  exit 1
fi

if ! rg -q 'T-492' "$LAYOUT_ROUTER" || ! rg -q 'documentation mesh is closed' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must declare T-446 doc mesh closed (T-492)"
  exit 1
fi

if ! rg -q 'T-587–T-588' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES must cite pending gate doc mesh T-587–T-588 (T-589)"
  exit 1
fi

if ! rg -q 'T-590' "$LAYOUT_ROUTER" || ! rg -q 'T-592' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES must cite product-gate mesh routers T-590 and layer SSOT T-592 (T-592)"
  exit 1
fi

if ! rg -q 'T-594' "$LAYOUT_ROUTER" || ! rg -q 'T-595' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES must cite closed product-gate doc mesh T-594/T-595 (T-596)"
  exit 1
fi

if ! rg -q 'T-597–T-606' "$LAYOUT_ROUTER" || ! rg -q 'closed' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES must declare +LiveDelegate arc closed T-597–T-606 (T-607)"
  exit 1
fi

if ! rg -q 'T-492' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must declare T-446 doc mesh closed (T-492)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$ROOT/docs/architecture/DEPENDENCY_LAYOUT.md"; then
  echo "DEPENDENCY_LAYOUT.md must link LAYOUT_INDEXES.md (T-236)"
  exit 1
fi

DEP_LAYOUT="$ROOT/docs/architecture/DEPENDENCY_LAYOUT.md"
if ! rg -q 'LiveDelegate' "$DEP_LAYOUT" || ! rg -q 'T-597' "$DEP_LAYOUT"; then
  echo "DEPENDENCY_LAYOUT.md must document +LiveDelegate file split T-597 (T-604)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$CATALOG" || ! rg -q 'T-603' "$CATALOG"; then
  echo "REGISTRY_CATALOG must document +LiveDelegate enforcement T-603 (T-604)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES must link ADDRESS_SEARCH_OBSERVE_MIGRATION (P-005 T-747)"
  exit 1
fi

if ! rg -q 'T-764' "$LAYOUT_ROUTER" || ! rg -q 'T-752' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES must cite macOS proof T-764/T-752 (T-759)"
  exit 1
fi

if ! rg -q 'SPACING_SCALE' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference SPACING_SCALE.md (T-237)"
  exit 1
fi

if ! rg -q 'POND_STORAGE' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference POND_STORAGE.md in table (T-237)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference EVENTS_CLIENT.md (T-238)"
  exit 1
fi

layout_events_row=$(rg 'Event pub/sub' "$LAYOUT_ROUTER" || true)
if [[ -z "$layout_events_row" ]] || ! echo "$layout_events_row" | rg -q 'ADR 0002'; then
  echo "LAYOUT_INDEXES.md Event pub/sub row must cite ADR 0002 (T-377)"
  exit 1
fi
if ! echo "$layout_events_row" | rg -q 'not ADR 0004'; then
  echo "LAYOUT_INDEXES.md Event pub/sub row must distinguish from ADR 0004 (T-377)"
  exit 1
fi

ADR0004="$ROOT/docs/architecture/adr/0004-composite-registration.md"
if ! rg -q 'EVENTS_CLIENT' "$ADR0004" || ! rg -q 'T-366' "$ADR0004"; then
  echo "ADR 0004 must link EVENTS_CLIENT and dependency boundary T-366 (T-377)"
  exit 1
fi

if ! rg -q 'DATE_LEGACY_FORMAT' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference DATE_LEGACY_FORMAT.md (T-239)"
  exit 1
fi

if ! rg -q 'APP_PHASE_CLIENT' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference APP_PHASE_CLIENT.md (T-239)"
  exit 1
fi

for token in FORMATTING_DEFAULTS CODING_DEFAULTS TEST_CI_POLICY; do
  if ! rg -q "$token" "$LAYOUT_ROUTER"; then
    echo "LAYOUT_INDEXES.md must reference $token (T-241)"
    exit 1
  fi
done

if ! rg -q 'Inventories and budgets' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must document Inventories and budgets (T-242)"
  exit 1
fi

if ! rg -q 'COMPONENT_ROOT_PRIMITIVES_INDEX' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference COMPONENT_ROOT_PRIMITIVES_INDEX.md (T-332)"
  exit 1
fi

if ! rg -q 'COMPONENT_ROOT_PRIMITIVES_INDEX' "$COMPONENT_HUB"; then
  echo "COMPONENT_INDEXES.md must reference COMPONENT_ROOT_PRIMITIVES_INDEX.md (T-332)"
  exit 1
fi

for token in GOVERNANCE_METRICS ENTROPY_INVENTORY CONCURRENCY_INVENTORY UNCHECKED_SENDABLE_INVENTORY UNCHECKED_SENDABLE_ROADMAP UNCHECKED_SENDABLE_CI_EVIDENCE; do
  if ! rg -q "$token" "$LAYOUT_ROUTER"; then
    echo "LAYOUT_INDEXES.md must reference $token (T-242)"
    exit 1
  fi
done

if ! rg -q 'LAYOUT_INDEXES' "$ROOT/docs/architecture/PRODUCT_GATES.md"; then
  echo "PRODUCT_GATES.md must link LAYOUT_INDEXES.md (T-235)"
  exit 1
fi

if ! rg -q 'T-439' "$ROOT/docs/architecture/PRODUCT_GATES.md"; then
  echo "PRODUCT_GATES.md must cite Sendable budget T-439 (T-448)"
  exit 1
fi

if ! rg -q 'T-585' "$ROOT/docs/architecture/PRODUCT_GATES.md"; then
  echo "PRODUCT_GATES.md must cite P-002 budget SSOT T-585 (T-587)"
  exit 1
fi

if ! rg -q 'T-588' "$ROOT/docs/architecture/PRODUCT_GATES.md"; then
  echo "PRODUCT_GATES.md must cite P-003 defaults mesh T-588 (T-588)"
  exit 1
fi

if ! rg -q 'T-587–T-588' "$ROOT/docs/architecture/PRODUCT_GATES.md"; then
  echo "PRODUCT_GATES.md must cite pending gate mesh T-587–T-588 (T-589)"
  exit 1
fi

if ! rg -q 'T-446' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must cite product gates ↔ Sendable T-446 (T-448)"
  exit 1
fi

if ! rg 'P-005' "$ENTROPY" | rg -q 'T-737' || ! rg 'P-005' "$ENTROPY" | rg -q 'T-733'; then
  echo "ENTROPY_INVENTORY must cite P-005 code prep T-733/T-737 (T-745)"
  exit 1
fi

if ! rg -q 'T-764' "$ENTROPY" || ! rg -q 'T-752' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY must cite macOS proof T-764/T-752 (T-762)"
  exit 1
fi

date_row=$(rg '^\| Date formatting \|' "$ENTROPY" || true)
if [[ -z "$date_row" ]] || ! echo "$date_row" | rg -q 'P-002 Sendable coupling'; then
  echo "ENTROPY_INVENTORY date row must cite P-002 Sendable coupling (T-467)"
  exit 1
fi

if [[ -z "$date_row" ]] || echo "$date_row" | rg -q 'blocks Cache Sendable'; then
  echo "ENTROPY date row must not claim P-002 blocks Cache Sendable post T-655 (T-656)"
  exit 1
fi

if [[ -z "$date_row" ]] || ! echo "$date_row" | rg -q 'T-585'; then
  echo "ENTROPY date row must cite P-002 budget SSOT T-585 (T-587)"
  exit 1
fi

if [[ -z "$date_row" ]] || echo "$date_row" | rg -q 'budget \*\*9\*\*'; then
  echo "ENTROPY date row must not cite stale Sendable budget 9 (T-662)"
  exit 1
fi

if [[ -z "$date_row" ]] || ! echo "$date_row" | rg -q 'T-660'; then
  echo "ENTROPY date row must cite package budget SSOT T-660 (T-662)"
  exit 1
fi

product_sendable_row=$(rg '^\| Sendable reductions vs product gates \|' "$ENTROPY" || true)
if [[ -z "$product_sendable_row" ]] || ! echo "$product_sendable_row" | rg -q 'T-585'; then
  echo "ENTROPY product-gates row must cite T-585 (T-587)"
  exit 1
fi
if [[ -z "$product_sendable_row" ]] || ! echo "$product_sendable_row" | rg -q 'T-588'; then
  echo "ENTROPY product-gates row must cite P-003 T-588 (T-588)"
  exit 1
fi
if [[ -z "$product_sendable_row" ]] || ! echo "$product_sendable_row" | rg -q 'T-589'; then
  echo "ENTROPY product-gates row must cite mesh umbrella T-589 (T-590)"
  exit 1
fi

app_phase_row=$(rg '^\| App phase dependency defaults \|' "$ENTROPY" || true)
if [[ -z "$app_phase_row" ]] || ! echo "$app_phase_row" | rg -q 'T-588'; then
  echo "ENTROPY AppPhase defaults row must cite P-003 mesh T-588 (T-588)"
  exit 1
fi

if ! rg -q 'T-446' "$CATALOG" || ! rg -q 'T-439' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md product gates row must cite Sendable T-446 (T-453)"
  exit 1
fi

gates_catalog_row=$(rg '^\| \[PRODUCT_GATES\.md\]' "$CATALOG" || true)
if [[ -z "$gates_catalog_row" ]] || ! echo "$gates_catalog_row" | rg -q 'T-585'; then
  echo "REGISTRY_CATALOG PRODUCT_GATES row must cite T-585 (T-587)"
  exit 1
fi
if [[ -z "$gates_catalog_row" ]] || ! echo "$gates_catalog_row" | rg -q 'T-588'; then
  echo "REGISTRY_CATALOG PRODUCT_GATES row must cite T-588 (T-588)"
  exit 1
fi
if [[ -z "$gates_catalog_row" ]] || ! echo "$gates_catalog_row" | rg -q 'T-589'; then
  echo "REGISTRY_CATALOG PRODUCT_GATES row must cite mesh umbrella T-589 (T-590)"
  exit 1
fi

if ! rg -q '0008-product-gates' "$CATALOG" || ! rg -q 'T-480' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must list ADR 0008 product gates (T-480)"
  exit 1
fi

if ! rg -q 'T-446' "$CONCURRENCY"; then
  echo "CONCURRENCY_INVENTORY.md must cite PRODUCT_GATES Sendable routing T-446 (T-453)"
  exit 1
fi

if ! rg -q 'T-589' "$CONCURRENCY"; then
  echo "CONCURRENCY_INVENTORY.md must cite product-gate doc mesh T-589 (T-592)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference LAYOUT_INDEXES.md (T-232)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$ARCH_MAP" || ! rg -q 'T-349–T-354' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must link COMPOSITE_REGISTRATION.md and range T-349–T-354 (T-362)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$ARCH_MAP" || ! rg -q 'not ADR 0004' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must distinguish EventsClient from ADR 0004 composites (T-383)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$MESH_HUB" || ! rg -q 'not ADR 0004' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must list EventsClient mesh (ADR 0002 vs 0004) (T-383)"
  exit 1
fi

MESH_DOMAIN="$ROOT/docs/architecture/COMPONENT_DOMAIN_SSOT_MESH.md"
if ! rg -q 'T-349' "$MESH_DOMAIN"; then
  echo "COMPONENT_DOMAIN_SSOT_MESH.md must cite Analytics composite dedupe T-349 (T-362)"
  exit 1
fi

ADR0003="$ROOT/docs/architecture/adr/0003-module-boundaries.md"
if ! rg -q 'LAYOUT_INDEXES' "$ADR0003"; then
  echo "adr/0003-module-boundaries.md must link LAYOUT_INDEXES.md (T-243)"
  exit 1
fi

if ! rg -q '0003-module-boundaries' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference adr/0003-module-boundaries.md (T-243)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$INDEX"; then
  echo "AUDIT_INDEX.md must reference LAYOUT_INDEXES.md (T-233)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$INDEX" || ! rg -q 'T-439' "$INDEX"; then
  echo "AUDIT_INDEX.md must cite Sendable site buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must reference LAYOUT_INDEXES.md (T-233)"
  exit 1
fi

if ! rg -q 'T-611' "$LIVE_WIRING" || ! rg -q 'Sync engines' "$LIVE_WIRING" || ! rg -q 'LiveEngine' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must document Sync engines +LiveEngine T-611 (T-615)"
  exit 1
fi

DEP_UNCHECKED="$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"
if ! rg -q 'T-619' "$DEP_UNCHECKED" || ! rg -q 'LiveEngine' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE active track must cite closed +LiveEngine T-619 (T-623)"
  exit 1
fi

if ! rg -q 'T-627' "$DEP_UNCHECKED" || ! rg -q 'closed T-627' "$DEP_UNCHECKED"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE must cite E-011 closed T-627 (T-628)"
  exit 1
fi

SSOT_MESHES="$ROOT/docs/architecture/GOVERNANCE_SSOT_MESHES.md"
if ! rg -q 'T-611' "$SSOT_MESHES" || ! rg -q 'LiveEngine' "$SSOT_MESHES"; then
  echo "GOVERNANCE_SSOT_MESHES must cite +LiveEngine T-611 (T-615)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LIVE_WIRING' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must reference +Live wiring mesh (T-283)"
  exit 1
fi

for hub in COMPONENT_INDEXES EXTENSION_INDEXES FOUNDATION_INDEXES; do
  hub_file="$ROOT/docs/architecture/${hub}.md"
  if ! rg -q 'LAYOUT_INDEXES' "$hub_file"; then
    echo "${hub}.md must link LAYOUT_INDEXES.md (T-233)"
    exit 1
  fi
done

if ! rg -q 'LAYOUT_INDEXES' "$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"; then
  echo "DEPENDENCY_REGISTRY.md must reference LAYOUT_INDEXES.md (T-233)"
  exit 1
fi

DEP_REGISTRY="$ROOT/docs/architecture/DEPENDENCY_REGISTRY.md"
if ! rg -q 'COMPOSITE_REGISTRATION' "$DEP_REGISTRY" || ! rg -q 'T-349–T-354' "$DEP_REGISTRY"; then
  echo "DEPENDENCY_REGISTRY.md must link COMPOSITE_REGISTRATION.md and range T-349–T-354 (T-366)"
  exit 1
fi

if rg 'Typealias client' "$DEP_REGISTRY" | rg -q 'ADR 0004'; then
  echo "DEPENDENCY_REGISTRY Patterns must not cite ADR 0004 for EventsClient typealias (T-373)"
  exit 1
fi
if ! rg 'Typealias client' "$DEP_REGISTRY" | rg -q 'ADR 0002'; then
  echo "DEPENDENCY_REGISTRY Patterns must cite ADR 0002 for EventsClient typealias (T-373)"
  exit 1
fi

EVENTS_DOC="$ROOT/docs/architecture/EVENTS_CLIENT.md"
if ! rg -q 'COMPOSITE_REGISTRATION' "$EVENTS_DOC" || ! rg -q 'T-349–T-354' "$EVENTS_DOC"; then
  echo "EVENTS_CLIENT.md must link COMPOSITE_REGISTRATION.md and range T-349–T-354 (T-367)"
  exit 1
fi

event_row=$(rg '^\| Event client \|' "$ENTROPY" || true)
if [[ -z "$event_row" ]]; then
  echo "ENTROPY_INVENTORY.md must contain Event client row"
  exit 1
fi
if echo "$event_row" | rg -q 'ADR 0004' && ! echo "$event_row" | rg -q 'not ADR 0004'; then
  echo "ENTROPY_INVENTORY Event client row must not cite ADR 0004 alone (T-371)"
  exit 1
fi
if ! echo "$event_row" | rg -q 'ADR 0002'; then
  echo "ENTROPY_INVENTORY Event client row must cite ADR 0002 (T-371)"
  exit 1
fi

if ! rg 'Dependency client shapes' "$ENTROPY" | rg -q 'not ADR 0004'; then
  echo "ENTROPY_INVENTORY enforcement must distinguish EventsClient from ADR 0004 (T-391)"
  exit 1
fi
if ! rg 'Composite dedupe' "$ENTROPY" | rg -q 'not.*EventsClient'; then
  echo "ENTROPY_INVENTORY enforcement must exclude EventsClient from composite dedupe (T-391)"
  exit 1
fi

if ! rg -q 'audit_dependency_client_tests' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must list dependency client tests audit (T-206)"
  exit 1
fi

if ! rg -q 'audit_dependency_supplemental_tests' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must list supplemental dependency tests audit (T-216)"
  exit 1
fi

supp_tests_row=$(rg '^\| Supplemental dependency tests \|' "$ENTROPY" || true)
if [[ -z "$supp_tests_row" ]] || ! echo "$supp_tests_row" | rg -q 'T-532'; then
  echo "ENTROPY supplemental tests row must cite T-532 Pond guards (T-534)"
  exit 1
fi

session_pond_row=$(rg '^\| Session count in Pond \|' "$ENTROPY" || true)
if [[ -z "$session_pond_row" ]]; then
  echo "ENTROPY_INVENTORY.md must contain Session count in Pond row"
  exit 1
fi
for token in T-520 T-521 T-523 T-534 audit_dependency_client_shapes; do
  if ! echo "$session_pond_row" | rg -q "$token"; then
    echo "ENTROPY_INVENTORY Session count row must cite $token (T-525)"
    exit 1
  fi
done

perkey_row=$(rg '^\| Per-key live \+ handler doc router \|' "$ENTROPY" || true)
if [[ -z "$perkey_row" ]]; then
  echo "ENTROPY_INVENTORY.md must contain per-key live doc router row"
  exit 1
fi
for token in T-520 T-523; do
  if ! echo "$perkey_row" | rg -q "$token"; then
    echo "ENTROPY_INVENTORY per-key live row must cite $token (T-525)"
    exit 1
  fi
done

live_wiring_row=$(rg '^\| Subfolder `\+Live` wiring' "$ENTROPY" || true)
if [[ -z "$live_wiring_row" ]] || ! echo "$live_wiring_row" | rg -q 'T-578–T-584'; then
  echo "ENTROPY +Live wiring row must cite delegate mesh T-578–T-584 (T-585)"
  exit 1
fi
if [[ -z "$live_wiring_row" ]] || ! echo "$live_wiring_row" | rg -q 'T-597'; then
  echo "ENTROPY +Live wiring row must cite +LiveDelegate file split T-597 (T-603)"
  exit 1
fi
if [[ -z "$live_wiring_row" ]] || ! echo "$live_wiring_row" | rg -q 'T-611'; then
  echo "ENTROPY +Live wiring row must cite +LiveEngine split T-611 (T-613)"
  exit 1
fi

if ! rg -q 'T-611' "$CATALOG" || ! rg -q 'LiveEngine' "$CATALOG"; then
  echo "REGISTRY_CATALOG must document +LiveEngine T-611 (T-613)"
  exit 1
fi

if ! rg -q 'T-611' "$SUMMARY" || ! rg -q 'T-612' "$SUMMARY" || ! rg -q 'LiveEngine' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY must document +LiveEngine rules T-611–T-612 (T-613)"
  exit 1
fi

if ! rg -q 'T-611' "$SENDABLE_ROADMAP" || ! rg -q 'LiveEngine' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite +LiveEngine closure T-611 (T-613)"
  exit 1
fi

if ! rg -q 'E-007 .+LiveEngine' "$SENDABLE_ROADMAP" || ! rg -q 'T-611–T-618' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed +LiveEngine arc T-618 (T-619)"
  exit 1
fi

if ! rg -q 'E-011' "$ENTROPY" || ! rg -q 'T-607' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY must document E-011 code queue T-607 (T-608)"
  exit 1
fi

if ! rg -q 'T-607' "$ARCH_MAP" || ! rg -q 'E-011' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP must cite T-607 pivot and E-011 (T-608)"
  exit 1
fi

if ! rg -q 'T-611' "$ARCH_MAP" || ! rg -q 'LiveEngine' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP must cite +LiveEngine T-611 (T-614)"
  exit 1
fi

AUDIO_PLAYER_DOC="$ROOT/docs/architecture/AUDIO_PLAYER_CLIENT.md"
if ! rg -q 'E-011' "$AUDIO_PLAYER_DOC" || ! rg -q 'T-608' "$AUDIO_PLAYER_DOC"; then
  echo "AUDIO_PLAYER_CLIENT must document E-011 design queue T-608"
  exit 1
fi

if ! rg -q 'T-611' "$AUDIO_PLAYER_DOC" || ! rg -q 'LiveEngine' "$AUDIO_PLAYER_DOC"; then
  echo "AUDIO_PLAYER_CLIENT must document +LiveEngine split T-611"
  exit 1
fi

if ! rg -q 'T-622' "$AUDIO_PLAYER_DOC" || ! rg -q 'agent exploration' "$AUDIO_PLAYER_DOC"; then
  echo "AUDIO_PLAYER_CLIENT must document E-011 agent exploration gate T-622"
  exit 1
fi

DEP_LAYOUT="$ROOT/docs/architecture/DEPENDENCY_LAYOUT.md"
if ! rg -q 'T-611' "$DEP_LAYOUT" || ! rg -q 'LiveEngine' "$DEP_LAYOUT"; then
  echo "DEPENDENCY_LAYOUT must document sync +LiveEngine T-611"
  exit 1
fi

SESSION_COUNTER_DOC="$ROOT/docs/architecture/SESSION_COUNTER_CLIENT.md"
if ! rg -q 'T-612' "$SESSION_COUNTER_DOC" || ! rg -q 'LiveEngine' "$SESSION_COUNTER_DOC"; then
  echo "SESSION_COUNTER_CLIENT must document +LiveEngine split T-612"
  exit 1
fi

if ! rg -q 'T-612' "$DEP_LAYOUT" || ! rg -q 'sessionCounter' "$DEP_LAYOUT"; then
  echo "DEPENDENCY_LAYOUT must document sessionCounter +LiveEngine T-612"
  exit 1
fi

if ! rg -q 'site budget' "$ENTROPY" || ! rg -q 'T-439' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must document Sendable site budget buckets (T-442)"
  exit 1
fi

sendable_budget_row=$(rg '^\| `@unchecked Sendable` site budget \|' "$ENTROPY" || true)
if [[ -z "$sendable_budget_row" ]] || ! echo "$sendable_budget_row" | rg -q '1\+5\+1'; then
  echo "ENTROPY Sendable site budget row must cite T-439 buckets 1\+5\+1 (T-660)"
  exit 1
fi
if [[ -z "$sendable_budget_row" ]] || ! echo "$sendable_budget_row" | rg -q 'T-566–T-572'; then
  echo "ENTROPY Sendable site budget row must cite closed bucket doc mesh T-566–T-572 (T-573)"
  exit 1
fi
if echo "$sendable_budget_row" | rg -q '\*\*5\*\* dependency'; then
  echo "ENTROPY must not cite stale 5 dependency Sendable bucket (T-639)"
  exit 1
fi

ADR0007="$ROOT/docs/architecture/adr/0007-unchecked-sendable-inventory.md"
if ! rg -q 'T-439' "$ADR0007" || ! rg -q 'audit_dependency_unchecked_sendable_sites' "$ADR0007"; then
  echo "ADR 0007 must document Sendable site inventory audits (T-442)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$ADR0007" || ! rg -q 'T-446' "$ADR0007"; then
  echo "ADR 0007 must cite product gates T-446 (T-476)"
  exit 1
fi

if ! rg -q 'T-589' "$ADR0007"; then
  echo "ADR 0007 must cite product-gate doc mesh T-589 (T-594)"
  exit 1
fi

if rg -q '\*\*5\*\* `Swift/Dependencies/' "$ADR0007"; then
  echo "ADR 0007 must cite 3 Swift/Dependencies Sendable bucket post T-550/T-555 (T-566)"
  exit 1
fi

if rg -q '\*\*3\*\* `Swift/Dependencies/' "$ADR0007"; then
  echo "ADR 0007 must cite 1 Swift/Dependencies Sendable bucket post T-717 (T-718)"
  exit 1
fi

if rg -q '\*\*2\*\* `Swift/Dependencies/' "$ADR0007"; then
  echo "ADR 0007 must cite 1 Swift/Dependencies Sendable bucket post T-717 (T-718)"
  exit 1
fi

if ! rg -q '\*\*1\*\* `Swift/Dependencies/' "$ADR0007" || ! rg -q 'T-627' "$ADR0007" || ! rg -q 'T-717' "$ADR0007"; then
  echo "ADR 0007 must cite 1 dependency @unchecked site, T-627, and T-717 (T-718)"
  exit 1
fi

if ! rg -q 'Package total \*\*7\*\*' "$ADR0007" || ! rg -q '1\+5\+1' "$ADR0007"; then
  echo "ADR 0007 must cite package total 7 and T-439 buckets 1+5+1 (T-717)"
  exit 1
fi

if ! rg -q '\*\*1\*\* component annotation' "$ADR0007" || ! rg -q 'T-660' "$ADR0007" || ! rg -q 'T-655' "$ADR0007"; then
  echo "ADR 0007 must cite 1 component site, T-655 Value Sendable, T-660 (T-660)"
  exit 1
fi

if rg -q '\*\*7\*\* component annotations' "$ADR0007" || rg -q 'Package total \*\*14\*\*' "$ADR0007"; then
  echo "ADR 0007 must not cite stale package total 14 or 7 component bucket (T-646)"
  exit 1
fi

ADR0009="$ROOT/docs/architecture/adr/0009-unchecked-sendable-ci-holds.md"
if ! rg -q 'PRODUCT_GATES' "$ADR0009" || ! rg -q 'T-446' "$ADR0009"; then
  echo "ADR 0009 must cite product gates T-446 (T-488)"
  exit 1
fi

if ! rg -q 'T-589' "$ADR0009"; then
  echo "ADR 0009 must cite product-gate doc mesh T-589 (T-594)"
  exit 1
fi

if ! rg -q 'T-627' "$ADR0009" || ! rg -q 'AUDIO_PLAYER_CLIENT' "$ADR0009"; then
  echo "ADR 0009 must cite E-011 closed T-627 (T-629)"
  exit 1
fi

if ! rg -q 'T-627' "$CATALOG" || ! echo "$(rg 'AUDIO_PLAYER_CLIENT' "$CATALOG" | head -1)" | rg -q 'T-627'; then
  echo "REGISTRY_CATALOG AUDIO_PLAYER row must cite E-011 closed T-627 (T-628)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$LIVE_WIRING" || ! rg -q 'T-446' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must cite product gates T-446 (T-488)"
  exit 1
fi

if ! rg -q 'T-589' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must cite product-gate doc mesh T-589 (T-594)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$LIVE_WIRING" || ! rg -q 'T-597' "$LIVE_WIRING"; then
  echo "DEPENDENCY_LIVE_WIRING must document +LiveDelegate split T-597 (T-601)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$ADR_0010" || ! rg -q 'T-597' "$ADR_0010"; then
  echo "ADR 0010 must document +LiveDelegate file split T-597 (T-601)"
  exit 1
fi

if ! rg -q 'audit_dependency_layout' "$ADR_0010" || ! rg -q 'T-603' "$ADR_0010"; then
  echo "ADR 0010 must cite audit_dependency_layout +LiveDelegate enforcement T-603"
  exit 1
fi

if ! rg -q 'LiveEngine' "$ADR_0010" || ! rg -q 'T-611' "$ADR_0010"; then
  echo "ADR 0010 must cross-reference E-007 +LiveEngine T-611 (T-616)"
  exit 1
fi

if ! rg -q 'serialized suites' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document serialized suites on TEST_CI_POLICY row"
  exit 1
fi

if ! rg -q 'CI test counts' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must document CI test counts on GOVERNANCE_METRICS row"
  exit 1
fi

if ! rg -q 'CI test budgets' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY.md must list CI test budgets under enforcement coverage"
  exit 1
fi

compile_metric="$(metric_value 'compile-excluded test suites')"
runtime_metric="$(metric_value 'Runtime CI test skips')"
serialized_metric="$(metric_value 'Serialized Swift Testing suites')"
policy_compile="$(rg -o 'Compile-excluded suites: [0-9]+' "$ROOT/docs/architecture/TEST_CI_POLICY.md" | head -1 | rg -o '[0-9]+' || true)"
policy_runtime="$(rg -o 'Runtime CI skips: [0-9]+' "$ROOT/docs/architecture/TEST_CI_POLICY.md" | head -1 | rg -o '[0-9]+' || true)"
policy_serialized="$(rg -o 'Serialized suites: [0-9]+' "$ROOT/docs/architecture/TEST_CI_POLICY.md" | head -1 | rg -o '[0-9]+' || true)"
[[ "$compile_metric" == "$policy_compile" && "$runtime_metric" == "$policy_runtime" && "$serialized_metric" == "$policy_serialized" ]] || {
  echo "REGISTRY_CATALOG: GOVERNANCE_METRICS CI budgets (compile $compile_metric, runtime $runtime_metric, serialized $serialized_metric) != TEST_CI_POLICY ($policy_compile, $policy_runtime, $policy_serialized)"
  exit 1
}

if ! rg -q "${policy_runtime} runtime skips" "$CATALOG"; then
  echo "REGISTRY_CATALOG.md TEST_CI row must document $policy_runtime runtime skips (T-192)"
  exit 1
fi

if ! rg -q "${policy_runtime} runtime skips" "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must document $policy_runtime runtime skips (T-193)"
  exit 1
fi

if ! rg -q "${policy_runtime} runtime skips" "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md CI test isolation row must cite $policy_runtime runtime skips (T-193)"
  exit 1
fi

if ! rg -q "${policy_runtime} runtime skips" "$AGENTS"; then
  echo "AGENTS.md must document $policy_runtime runtime skips (T-194)"
  exit 1
fi

for script in audit_layout_ssot audit_spacing_scale audit_theme_test_isolation; do
  if ! rg -q "${script}" "$SUMMARY"; then
    echo "GOVERNANCE_SUMMARY.md must reference ${script}.sh (layout SSOT chain)"
    exit 1
  fi
done

ADR0002="$ROOT/docs/architecture/adr/0002-dependency-client-template.md"
if ! rg -q 'SessionCounterPondStorage' "$ADR0002"; then
  echo "ADR 0002 must document live storage helper pattern (T-170)"
  exit 1
fi

if ! rg -q 'audit_dependency_layout' "$ADR0002"; then
  echo "ADR 0002 must reference audit_dependency_layout.sh (live placement; T-183)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_REGISTRY' "$ADR0002"; then
  echo "ADR 0002 must link DEPENDENCY_REGISTRY live wiring (T-183)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$ADR0002"; then
  echo "ADR 0002 must link EVENTS_CLIENT.md (T-211)"
  exit 1
fi

if ! rg -q 'COMPOSITE_REGISTRATION' "$ADR0002" || ! rg -q 'T-366' "$ADR0002"; then
  echo "ADR 0002 must distinguish EventsClient from ADR 0004 composites (T-375)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_CLIENT_TESTS' "$ADR0002"; then
  echo "ADR 0002 must link DEPENDENCY_CLIENT_TESTS.md (T-211)"
  exit 1
fi

if ! rg -q 'ROOT_DEPENDENCY_CLIENTS' "$ADR0002"; then
  echo "ADR 0002 must link ROOT_DEPENDENCY_CLIENTS.md (T-215)"
  exit 1
fi

if ! rg -q 'HOST_WIRED_DEPENDENCY_CLIENTS' "$ADR0002"; then
  echo "ADR 0002 must link HOST_WIRED_DEPENDENCY_CLIENTS.md (T-215)"
  exit 1
fi

if ! rg -q '0010-platform-live-delegates' "$ADR0002"; then
  echo "ADR 0002 must link ADR 0010 platform delegates (T-288)"
  exit 1
fi

if ! rg -q 'LiveEngine' "$ADR0002" || ! rg -q 'T-611' "$ADR0002"; then
  echo "ADR 0002 must document E-007 +LiveEngine T-611 (T-620)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$ADR0002" || ! rg -q 'T-597' "$ADR0002"; then
  echo "ADR 0002 must document +LiveDelegate file split T-597 (T-602)"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$ADR0002"; then
  echo "ADR 0002 must link LAYOUT_INDEXES.md (T-244)"
  exit 1
fi

if ! rg -q '0002-dependency-client' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must reference adr/0002-dependency-client-template.md (T-244)"
  exit 1
fi

if ! rg -q 'Agent work queue' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must document post-mesh agent queue (T-245)"
  exit 1
fi

if ! rg -q 'T-419' "$LAYOUT_ROUTER" || ! rg -q 'T-400–T-415' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must cite Sendable component closure and dependency track (T-420)"
  exit 1
fi

if ! rg -q 'T-534' "$LAYOUT_ROUTER" || ! rg -q 'T-517' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must declare Pond session track closed through T-534 (T-538)"
  exit 1
fi

if ! rg -q 'audit_dependency_unchecked_sendable_sites' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must route dependency Sendable site audit (T-436)"
  exit 1
fi

if ! rg -q 'T-578' "$LAYOUT_ROUTER" || ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must route per-key delegate Sendable mesh T-578 (T-580)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$LAYOUT_ROUTER" || ! rg -q 'T-597' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must document +LiveDelegate file split T-597 (T-603)"
  exit 1
fi

if ! rg -q 'audit_sendable_primitives_sites' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must route primitive Sendable site audit (T-437)"
  exit 1
fi

if rg -q '18 sites' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must not cite stale 18-site Sendable mesh (T-639)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$LAYOUT_ROUTER" || ! rg -q 'T-439' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must cite Sendable buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

unchecked_catalog_row=$(rg 'UNCHECKED_SENDABLE_INVENTORY' "$CATALOG" || true)
if [[ -z "$unchecked_catalog_row" ]] || ! echo "$unchecked_catalog_row" | rg -q '1\+5\+1'; then
  echo "REGISTRY_CATALOG unchecked inventory row must cite T-439 buckets 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'UNCHECKED_SENDABLE_ROADMAP' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must link UNCHECKED_SENDABLE_ROADMAP.md (T-245)"
  exit 1
fi

if ! rg -q 'T-632' "$SUMMARY" || ! rg -q 'Component spike queue' "$SUMMARY" || ! rg -q 'E-006' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY must cite component spike queue T-632 rank E-006 (T-632)"
  exit 1
fi

if ! rg -q 'T-400–T-415' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite Sendable call-site spikes T-400–T-415 (T-417)"
  exit 1
fi

if ! rg -q 'T-422' "$SUMMARY" || ! rg -q 'T-425' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite Sendable site inventories T-422/T-425 (T-431)"
  exit 1
fi

if ! rg -q 'T-578–T-584' "$SUMMARY" || ! rg -q 'T-583' "$SUMMARY" || ! rg -q 'T-585' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite delegate mesh T-578–T-584, T-583 catalog, T-585 P-002 (T-586)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$SUMMARY" || ! rg -q 'T-597' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite +LiveDelegate file split T-597 (T-603)"
  exit 1
fi

if ! rg -q 'T-587' "$SUMMARY" || ! rg -q 'T-588' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite product gate mesh T-587/T-588 (T-589)"
  exit 1
fi

if ! rg -q 'T-594' "$SUMMARY" || ! rg -q 'T-595' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite closed product-gate doc mesh T-594/T-595 (T-596)"
  exit 1
fi

if ! rg -q 'T-439' "$SUMMARY" || ! rg -q '1\+5\+1' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must cite Sendable site budget T-439 (T-442)"
  exit 1
fi

if ! rg -q 'budget \(7\)' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md Inventories must cite @unchecked Sendable budget (7) (T-717)"
  exit 1
fi

if ! rg -q '15954855' "$SUMMARY" || ! rg -q '46735301629' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY macOS section must cite latest green 15954855 (T-764)"
  exit 1
fi

if ! rg -q 'cancel-in-progress' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY must cite PR CI concurrency batching (T-751)"
  exit 1
fi
if ! rg -q 'T-737' "$SUMMARY" || ! rg -q 'T-733' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY must cite P-005 prep T-737 latest green (T-738)"
  exit 1
fi
if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY must link ADDRESS_SEARCH_OBSERVE_MIGRATION (P-005 T-740)"
  exit 1
fi

if rg -q 'budget \(8\)' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must not cite stale @unchecked Sendable budget (8) (T-717)"
  exit 1
fi

if rg -q 'budget \(12\)' "$SUMMARY" || rg -q 'budget \(9\)' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must not cite stale @unchecked Sendable budget 9/12 (T-660)"
  exit 1
fi

if rg -q 'doc mesh \(14 sites\)' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must not cite stale 14-site Sendable doc mesh (T-651)"
  exit 1
fi

if rg -q 'doc mesh \(\*\*8\*\* sites\)' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must cite 7-site Sendable doc mesh post T-717 (T-718)"
  exit 1
fi

if ! rg -q 'doc mesh \(\*\*7\*\* sites\)' "$LAYOUT_ROUTER"; then
  echo "LAYOUT_INDEXES.md must cite 7-site Sendable doc mesh (T-717)"
  exit 1
fi

for needle in 'SPACING_SCALE.md' 'TEST_CI_POLICY' '0005-metadata-and-theme-globals' 'GOVERNANCE_METRICS.md'; do
  if ! rg -q "$needle" "$AGENTS"; then
    echo "AGENTS.md must reference $needle (layout spacing SSOT; T-145)"
    exit 1
  fi
done

if ! rg -q 'DEPENDENCY_LAYOUT' "$AGENTS"; then
  echo "AGENTS.md must reference DEPENDENCY_LAYOUT.md (dependency live placement; T-182)"
  exit 1
fi

if ! rg -q 'audit_dependency_layout' "$AGENTS"; then
  echo "AGENTS.md must reference audit_dependency_layout.sh (T-182)"
  exit 1
fi

if ! rg -q 'EVENTS_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference EVENTS_CLIENT.md (T-210)"
  exit 1
fi

if ! rg -q 'not ADR 0004' "$AGENTS"; then
  echo "AGENTS.md must distinguish EventsClient from ADR 0004 composites (T-379)"
  exit 1
fi

summary_events_row=$(rg 'EventsClient' "$SUMMARY" | rg 'typealias' || true)
if [[ -z "$summary_events_row" ]] || ! echo "$summary_events_row" | rg -q 'not ADR 0004'; then
  echo "GOVERNANCE_SUMMARY EventsClient rule must cite not ADR 0004 composite (T-379)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_CLIENT_TESTS' "$AGENTS"; then
  echo "AGENTS.md must reference DEPENDENCY_CLIENT_TESTS.md (T-210)"
  exit 1
fi

if ! rg -q 'ROOT_DEPENDENCY_CLIENTS' "$AGENTS"; then
  echo "AGENTS.md must reference ROOT_DEPENDENCY_CLIENTS.md (T-214)"
  exit 1
fi

if ! rg -q 'HOST_WIRED_DEPENDENCY_CLIENTS' "$AGENTS"; then
  echo "AGENTS.md must reference HOST_WIRED_DEPENDENCY_CLIENTS.md (T-214)"
  exit 1
fi

if ! rg -q 'POND_STORAGE' "$AGENTS"; then
  echo "AGENTS.md must reference POND_STORAGE.md (T-223)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference ADDRESS_SEARCH_CLIENT.md (T-223)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$AGENTS" || ! rg -q 'T-737' "$AGENTS"; then
  echo "AGENTS.md must reference ADDRESS_SEARCH_OBSERVE_MIGRATION P-005 prep (T-753)"
  exit 1
fi

if ! rg -q 'T-752' "$AGENTS" || ! rg -q 'T-764' "$AGENTS"; then
  echo "AGENTS.md must cite macOS proof T-764/T-752 (T-760)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATIONS_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference PUSH_NOTIFICATIONS_CLIENT.md (T-279)"
  exit 1
fi

if ! rg -q 'AUDIO_PLAYER_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference AUDIO_PLAYER_CLIENT.md (T-280)"
  exit 1
fi

if ! rg -q 'SESSION_COUNTER_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference SESSION_COUNTER_CLIENT.md (T-281)"
  exit 1
fi

if ! rg -q 'REQUEST_REVIEW_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference REQUEST_REVIEW_CLIENT.md (T-506)"
  exit 1
fi

if ! rg -q 'HAPTIC_FEEDBACK_CLIENT' "$AGENTS"; then
  echo "AGENTS.md must reference HAPTIC_FEEDBACK_CLIENT.md (T-511)"
  exit 1
fi

if ! rg -q '0010-platform-live-delegates' "$AGENTS"; then
  echo "AGENTS.md must reference ADR 0010 platform delegates (T-289)"
  exit 1
fi

if ! rg -q '0011-pond-codable-storage' "$AGENTS"; then
  echo "AGENTS.md must reference ADR 0011 Pond Codable SSOT (T-338)"
  exit 1
fi

if ! rg -q 'COMPONENT_DOMAIN_SSOT_MESH' "$AGENTS"; then
  echo "AGENTS.md must reference COMPONENT_DOMAIN_SSOT_MESH.md (T-313)"
  exit 1
fi

if ! rg -q 'GOVERNANCE_SSOT_MESHES' "$AGENTS"; then
  echo "AGENTS.md must reference GOVERNANCE_SSOT_MESHES.md (T-315)"
  exit 1
fi

if ! rg -q 'EXTENSION_SSOT_MESHES' "$AGENTS"; then
  echo "AGENTS.md must reference EXTENSION_SSOT_MESHES.md (T-330)"
  exit 1
fi

if ! rg -q 'COMPONENT_INDEXES' "$AGENTS"; then
  echo "AGENTS.md must reference COMPONENT_INDEXES.md (T-227)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_SUPPLEMENTAL_TESTS' "$AGENTS"; then
  echo "AGENTS.md must reference DEPENDENCY_SUPPLEMENTAL_TESTS.md (T-218)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_UNCHECKED_SENDABLE' "$AGENTS"; then
  echo "AGENTS.md must reference DEPENDENCY_UNCHECKED_SENDABLE.md (T-306)"
  exit 1
fi

if ! rg -q 'audit_dependency_unchecked_sendable_sites' "$AGENTS" || ! rg -q 'audit_sendable_primitives_sites' "$AGENTS"; then
  echo "AGENTS.md must reference Sendable site inventory audits (T-431)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$AGENTS" || ! rg -q 'T-439' "$AGENTS"; then
  echo "AGENTS.md must cite Sendable site buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$AGENTS" || ! rg -q 'T-578' "$AGENTS"; then
  echo "AGENTS.md must route per-key delegate Sendable mesh T-578 (T-581)"
  exit 1
fi

if ! rg -q 'LiveEngine' "$AGENTS" || ! rg -q 'T-611' "$AGENTS"; then
  echo "AGENTS.md must document +LiveEngine file split T-611 (T-616)"
  exit 1
fi

if ! rg -q 'T-627' "$AGENTS" || ! rg -q 'closed T-627' "$AGENTS"; then
  echo "AGENTS.md must cite E-011 closed T-627 (T-628)"
  exit 1
fi

CI_EVIDENCE="$ROOT/docs/architecture/UNCHECKED_SENDABLE_CI_EVIDENCE.md"
if ! rg -q 'T-627' "$CI_EVIDENCE" || ! rg -q 'closed T-627' "$CI_EVIDENCE"; then
  echo "UNCHECKED_SENDABLE_CI_EVIDENCE must cite E-011 closed T-627 (T-628)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$AGENTS" || ! rg -q 'T-597' "$AGENTS"; then
  echo "AGENTS.md must document +LiveDelegate file split T-597 (T-603)"
  exit 1
fi

if ! rg -q '\*\*44\*\* checks' "$AGENTS"; then
  echo "AGENTS.md must cite 44 architecture audits (T-513)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_LIVE_WIRING' "$AGENTS"; then
  echo "AGENTS.md must reference DEPENDENCY_LIVE_WIRING.md (T-271)"
  exit 1
fi

STATELESS_DOC="$ROOT/docs/architecture/STATELESS_LIVE_DEPENDENCY_CLIENTS.md"
if [[ ! -f "$STATELESS_DOC" ]]; then
  echo "Missing STATELESS_LIVE_DEPENDENCY_CLIENTS.md (T-282)"
  exit 1
fi

if ! rg -q 'audit_unchecked_sendable_ci_holds' "$STATELESS_DOC"; then
  echo "STATELESS_LIVE_DEPENDENCY_CLIENTS.md must reference audit_unchecked_sendable_ci_holds.sh"
  exit 1
fi

if ! rg -q 'STATELESS_LIVE_DEPENDENCY_CLIENTS' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference STATELESS_LIVE_DEPENDENCY_CLIENTS.md (T-282)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATIONS_CLIENT' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md must reference live client SSOT mesh (T-282)"
  exit 1
fi

if ! rg -q 'VARIANT_SPLIT_CLIENTS' "$AGENTS"; then
  echo "AGENTS.md must reference VARIANT_SPLIT_CLIENTS.md (T-217)"
  exit 1
fi

if ! rg -q '@Suite\(\.serialized\)' "$AGENTS"; then
  echo "AGENTS.md must reference @Suite(.serialized) (CI test policy; T-158)"
  exit 1
fi

if ! rg -q 'audit_theme_test_isolation' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference audit_theme_test_isolation.sh for layout ownership"
  exit 1
fi

if ! rg -q 'audit_ci_test_policy' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must reference audit_ci_test_policy.sh for CI test isolation"
  exit 1
fi

if ! rg -q 'ROOT_DEPENDENCY_CLIENTS' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must link ROOT_DEPENDENCY_CLIENTS.md (T-214)"
  exit 1
fi

if ! rg -q 'HOST_WIRED_DEPENDENCY_CLIENTS' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must link HOST_WIRED_DEPENDENCY_CLIENTS.md (T-214)"
  exit 1
fi

if ! rg -q 'SESSION_COUNTER_CLIENT' "$ARCH_MAP" || ! rg -q 'REQUEST_REVIEW_CLIENT' "$ARCH_MAP" || ! rg -q 'DEPENDENCY_SUPPLEMENTAL_TESTS' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md DI row must link session/review clients and supplemental tests (T-532; T-534)"
  exit 1
fi

if ! rg -q 'T-422' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must cite dependency Sendable site inventory (T-444)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$ARCH_MAP" || ! rg -q 'T-439' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must cite Sendable site buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'T-643' "$ARCH_MAP" || ! rg -q 'E-002b' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must cite E-002b closed T-643 (T-650)"
  exit 1
fi

if ! rg -q 'T-578' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must cite per-key delegate Sendable mesh T-578 (T-580)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$ARCH_MAP" || ! rg -q 'T-597' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must document +LiveDelegate file split T-597 (T-603)"
  exit 1
fi

doc_unchecked="$(awk -F'|' 'index($2, "@unchecked Sendable in Sources/Xcore") > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$ROOT/docs/architecture/GOVERNANCE_METRICS.md")"
if [[ -z "$doc_unchecked" ]]; then
  echo "GOVERNANCE_METRICS.md must list @unchecked Sendable in Sources/Xcore"
  exit 1
fi
unchecked_row="| \`@unchecked Sendable\` ($doc_unchecked) |"
if ! rg -qF "$unchecked_row" "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md Sendable state row must match GOVERNANCE_METRICS ($doc_unchecked; T-559)"
  exit 1
fi

if ! rg -qF "${doc_unchecked} \`@unchecked\`" "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES.md must cite @unchecked budget $doc_unchecked (T-559)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$MESH_HUB" || ! rg -q 'T-439' "$MESH_HUB"; then
  echo "GOVERNANCE_SSOT_MESHES must cite Sendable buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

SENDABLE_MESH="$ROOT/docs/architecture/UNCHECKED_SENDABLE_SSOT_MESH.md"
if ! rg -q '1\+5\+1' "$SENDABLE_MESH" || ! rg -q 'T-439' "$SENDABLE_MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite T-439 buckets 1\+5\+1 (T-660)"
  exit 1
fi

if ! rg -q 'T-578' "$SENDABLE_MESH" || ! rg -q 'T-578' "$MESH_HUB"; then
  echo "Sendable mesh hub docs must cite per-key delegate mesh T-578 (T-579)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$SENDABLE_MESH" || ! rg -q 'T-597' "$SENDABLE_MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must document +LiveDelegate T-597 (T-607)"
  exit 1
fi

if ! rg -q 'Component spike queue \(T-632\)' "$SENDABLE_MESH" || ! rg -q 'E-006' "$SENDABLE_MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite component spike queue T-632 (T-632)"
  exit 1
fi

if ! rg -q 'T-619' "$SENDABLE_MESH" || ! rg -q 'T-627' "$SENDABLE_MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite closed +LiveEngine T-619 and E-011 T-627"
  exit 1
fi

if ! rg -q 'T-737' "$SENDABLE_MESH" || ! rg -q 'T-733' "$SENDABLE_MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite P-005 prep T-733/T-737 (T-744)"
  exit 1
fi

if ! rg -q 'closed T-597–T-606' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP active table must declare +LiveDelegate arc closed (T-607)"
  exit 1
fi

if ! rg -q 'P-005.*rank \*\*1\*\*' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must route P-005 as delegate rank 1 (T-724)"
  exit 1
fi

if ! rg -q 'T-737' "$SENDABLE_ROADMAP" || ! rg -q 'T-733' "$SENDABLE_ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite P-005 code prep T-733/T-737 (T-742)"
  exit 1
fi

CACHE_COMPONENT="$ROOT/docs/architecture/CACHE_COMPONENT.md"
if rg -q 'rank \*\*2\*\*.*P-005' "$CACHE_COMPONENT"; then
  echo "CACHE_COMPONENT.md must not cite stale P-005 rank 2 (T-724)"
  exit 1
fi

if ! rg -q 'closed T-597–T-606' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY must declare +LiveDelegate arc closed T-597–T-606 (T-607)"
  exit 1
fi

comp_domain_mesh="$ROOT/docs/architecture/COMPONENT_DOMAIN_SSOT_MESH.md"
if ! rg -qF "$unchecked_row" "$comp_domain_mesh"; then
  echo "COMPONENT_DOMAIN_SSOT_MESH.md must cite @unchecked budget $doc_unchecked (T-559)"
  exit 1
fi

if ! rg -q 'T-643' "$comp_domain_mesh" || ! rg -q 'E-002b' "$comp_domain_mesh"; then
  echo "COMPONENT_DOMAIN_SSOT_MESH.md must cite Pond E-002b closed T-643 (T-650)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$ARCH_MAP" || ! rg -q 'T-446' "$ARCH_MAP" || ! rg -q 'audit_product_gates' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must link product gates state ownership (T-446; T-496)"
  exit 1
fi
if ! rg -q 'T-587' "$ARCH_MAP" || ! rg -q 'T-589' "$ARCH_MAP"; then
  echo "ARCHITECTURE_MAP.md must cite product-gate doc mesh T-587–T-589 (T-590)"
  exit 1
fi

if ! rg -q 'audit_product_gates' "$SUMMARY" || ! rg -q 'T-446' "$SUMMARY" || ! rg -q '0008' "$SUMMARY"; then
  echo "GOVERNANCE_SUMMARY.md rules table must cite product gates ADR 0008 (T-496)"
  exit 1
fi

ADR0005="$ROOT/docs/architecture/adr/0005-metadata-and-theme-globals.md"
if ! rg -q 'T-161' "$ADR0005"; then
  echo "ADR 0005 must document ThemeLayoutTests scale token policy (T-161–T-164)"
  exit 1
fi

ADR0008="$ROOT/docs/architecture/adr/0008-product-gates-index.md"
if ! rg -q 'T-167' "$ADR0008"; then
  echo "ADR 0008 must document gate SSOT enforcement audits (T-167–T-168)"
  exit 1
fi

if ! rg -q 'T-446' "$ADR0008" || ! rg -q 'T-439' "$ADR0008"; then
  echo "ADR 0008 must cite Sendable budget T-446 (T-477)"
  exit 1
fi

if ! rg -q 'T-589' "$ADR0008"; then
  echo "ADR 0008 must cite product-gate doc mesh T-589 (T-592)"
  exit 1
fi

if ! rg -q 'T-733' "$ADR0008" || ! rg -q 'T-737' "$ADR0008" || ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$ADR0008"; then
  echo "ADR 0008 must cite P-005 prep T-733/T-737 observe migration (T-747)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$AGENTS" || ! rg -q 'T-446' "$AGENTS"; then
  echo "AGENTS.md must reference PRODUCT_GATES Sendable routing T-446 (T-482)"
  exit 1
fi
if ! rg -q 'T-589' "$AGENTS"; then
  echo "AGENTS.md must cite product-gate doc mesh umbrella T-589 (T-590)"
  exit 1
fi

if ! rg -q 'HOST_WIRED|ROOT_INLINE_LIVE' "$INDEX"; then
  echo "AUDIT_INDEX.md must document dependency layout enforcement (+Live, root, host-wired; T-184)"
  exit 1
fi

if ! rg -q 'VARIANT_SPLIT' "$INDEX"; then
  echo "AUDIT_INDEX.md must document VARIANT_SPLIT_CLIENTS (T-186)"
  exit 1
fi

if ! rg 'audit_dependency_client_shapes' "$INDEX" | rg -q 'not ADR 0004'; then
  echo "AUDIT_INDEX.md must distinguish EventsClient shapes from ADR 0004 (T-389)"
  exit 1
fi
if ! rg 'audit_composite_registration' "$INDEX" | rg -q 'not.*EventsClient'; then
  echo "AUDIT_INDEX.md composite audit row must exclude EventsClient (T-389)"
  exit 1
fi

if rg -q '41 checks' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must not cite stale 41 audit checks (T-494)"
  exit 1
fi

if rg -q '43 checks' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must not cite stale 43 audit checks (T-513)"
  exit 1
fi

if ! rg -q '44 checks' "$CATALOG"; then
  echo "REGISTRY_CATALOG.md must cite 44 audit checks (T-513)"
  exit 1
fi

echo "Registry catalog inventory budgets passed (#warning $entropy_catalog, concurrency $concurrency_catalog, unchecked $unchecked_catalog)."