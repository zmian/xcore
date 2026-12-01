#!/usr/bin/env bash
# Ensures UNCHECKED_SENDABLE_INVENTORY.md stays in sync with @unchecked Sendable usage.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INVENTORY="$ROOT/docs/architecture/UNCHECKED_SENDABLE_INVENTORY.md"
ROADMAP="$ROOT/docs/architecture/UNCHECKED_SENDABLE_ROADMAP.md"
SOURCES="$ROOT/Sources/Xcore"

if rg -q '@unchecked Sendable' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  live_count="$(rg -c '@unchecked Sendable' "$SOURCES" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
else
  live_count=0
fi
doc_count="$(rg -o 'Total: [0-9]+' "$INVENTORY" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_count" ]]; then
  echo "Could not read total from UNCHECKED_SENDABLE_INVENTORY.md"
  exit 1
fi

if [[ "$live_count" != "$doc_count" ]]; then
  echo "Unchecked Sendable inventory out of date: found $live_count, doc says $doc_count"
  echo "Update docs/architecture/UNCHECKED_SENDABLE_INVENTORY.md and GOVERNANCE_METRICS.md"
  exit 1
fi

if [[ ! -f "$ROADMAP" ]]; then
  echo "Missing UNCHECKED_SENDABLE_ROADMAP.md"
  exit 1
fi

roadmap_open="$(rg -o 'Open annotations: [0-9]+' "$ROADMAP" | head -1 | rg -o '[0-9]+' || true)"
if [[ -z "$roadmap_open" || "$roadmap_open" != "$live_count" ]]; then
  echo "UNCHECKED_SENDABLE_ROADMAP open count must be $live_count (got ${roadmap_open:-missing})"
  exit 1
fi

for path in "$INVENTORY" "$ROADMAP"; do
  if ! rg -q 'LAYOUT_INDEXES' "$path"; then
    echo "$(basename "$path") must link LAYOUT_INDEXES.md (T-242)"
    exit 1
  fi
done

if ! rg -q 'Active code track' "$ROADMAP" || ! rg -q 'T-366–T-391' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP.md must document active code track after events mesh (T-399)"
  exit 1
fi

for spike in T-400 T-402 T-404 T-408 T-412 T-415; do
  if ! rg -q "$spike" "$ROADMAP"; then
    echo "UNCHECKED_SENDABLE_ROADMAP.md must cite design spike $spike"
    exit 1
  fi
done

MESH="$ROOT/docs/architecture/UNCHECKED_SENDABLE_SSOT_MESH.md"
if [[ ! -f "$MESH" ]]; then
  echo "Missing UNCHECKED_SENDABLE_SSOT_MESH.md (T-307)"
  exit 1
fi

if ! rg -q 'Design spikes \(call-site audits, T-400–T-415\)' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH.md must document T-400–T-415 call-site spike track"
  exit 1
fi

if ! rg -q 'Component call-site spikes \(closed \*\*T-400–T-415\*\*\)' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP.md must document closed component spike batch T-400–T-415 (T-417)"
  exit 1
fi

if ! rg -q 'Active track \(post T-415, T-419\)' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must document dependency active track (T-419)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PLATFORM_DELEGATE_SPIKE' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must link platform delegate spike (T-669)"
  exit 1
fi

if ! rg -q 'P-004' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md" || \
   ! rg -q 'P-005' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must cite P-004/P-005 delegate gates (T-679)"
  exit 1
fi

if ! rg -q 'PUSH_NOTIFICATION_CENTER_HOST_INTEGRATION' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must link push host integration SSOT (T-688)"
  exit 1
fi

if ! rg -q 'ADDRESS_SEARCH_OBSERVE_MIGRATION' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must link address observe migration SSOT (T-688)"
  exit 1
fi

if ! rg -q 'fromCompletionDisplayStrings' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md" || ! rg -q 'T-728' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must cite address mapper T-728 (T-732)"
  exit 1
fi

if ! rg -q '0013-host-notification-center-delegate' "$ROOT/docs/architecture/DEPENDENCY_UNCHECKED_SENDABLE.md"; then
  echo "DEPENDENCY_UNCHECKED_SENDABLE.md must link ADR 0013 (T-679)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_PLATFORM_DELEGATE_SPIKE' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must link DEPENDENCY_PLATFORM_DELEGATE_SPIKE (T-669)"
  exit 1
fi

if ! rg -q 'P-005.*rank \*\*1\*\*' "$ROADMAP" || rg -q 'P-005.*rank \*\*2\*\*' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must route P-005 as rank 1 not rank 2 (T-724)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_UNCHECKED_SENDABLE' "$ROADMAP" || ! rg -q 'T-419' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP active table must route dependency work (T-419)"
  exit 1
fi

if ! rg -q 'T-422' "$ROADMAP" || ! rg -q 'T-425' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite site inventory audits T-422 and T-425 (T-430)"
  exit 1
fi

if ! rg -q 'T-439' "$ROADMAP" || ! rg -q '1\+5\+1' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite site budget buckets T-439 1+5+1 (T-717)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$INVENTORY" || ! rg -q 'T-439' "$INVENTORY"; then
  echo "UNCHECKED_SENDABLE_INVENTORY must cite T-439 site buckets 1\+5\+1 (T-717)"
  exit 1
fi

if rg -q '3\+5\+8' "$INVENTORY" || rg -q '3\+5\+8' "$ROADMAP"; then
  echo "Sendable inventory docs must not cite stale bucket sum 3+5+8 (T-627)"
  exit 1
fi

if rg -q '5\+5\+8' "$INVENTORY" || rg -q '5\+5\+8' "$ROADMAP"; then
  echo "Sendable inventory docs must not cite stale bucket sum 5+5+8 (T-567)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$ROADMAP" || ! rg -q 'T-446' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must link product gates T-446 (T-474)"
  exit 1
fi

if ! rg -q 'ADR 0012 dependency payloads' "$ROADMAP" || ! rg -q 'T-546–T-563' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed ADR 0012 track T-546–T-563 (T-564)"
  exit 1
fi

if ! rg -q 'T-439 bucket doc mesh' "$ROADMAP" || ! rg -q 'T-566–T-572' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed T-439 bucket doc mesh (T-573)"
  exit 1
fi

if ! rg -q 'T-578–T-584' "$ROADMAP" || ! rg -q 'Dependency delegate doc mesh' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed delegate doc mesh T-578–T-584 (T-581)"
  exit 1
fi

if ! rg -q 'P-002 budget SSOT' "$ROADMAP" || ! rg -q 'T-585' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed P-002 budget SSOT T-585 (T-587)"
  exit 1
fi

if ! rg -q 'P-003 product-gate mesh' "$ROADMAP" || ! rg -q 'T-588' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed P-003 mesh T-588 (T-588)"
  exit 1
fi

if ! rg -q 'Pending product gates' "$ROADMAP" || ! rg -q 'T-587–T-588' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document pending gate mesh T-587–T-588 (T-589)"
  exit 1
fi

if ! rg -q 'T-589:' "$ROADMAP" || ! rg -q 'T-590' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite mesh umbrella T-589 and index routers T-590 (T-591)"
  exit 1
fi

if ! rg -q 'T-587–T-594' "$ROADMAP" || ! rg -q 'T-595' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document closed product-gate doc mesh T-587–T-594 / T-595 (T-596)"
  exit 1
fi

if rg -q 'handlers \(6 sites\)' "$ROADMAP" || rg -q 'delegates \(\*\*2\*\* site' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must cite 1 dependency delegate site post T-717 (T-726)"
  exit 1
fi

SENDABLE_MESH="$ROOT/docs/architecture/UNCHECKED_SENDABLE_SSOT_MESH.md"
if rg -q 'delegates \(\*\*2\*\* site' "$SENDABLE_MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite 1 dependency delegate site (T-726)"
  exit 1
fi

ENTROPY="$ROOT/docs/architecture/ENTROPY_INVENTORY.md"
if rg -q 'delegates \(\*\*2\*\* site' "$ENTROPY"; then
  echo "ENTROPY_INVENTORY must cite 1 dependency delegate site post T-717 (T-726)"
  exit 1
fi

if ! rg -q 'Component spike queue \(T-632\)' "$ROADMAP" || ! rg -q 'DoneSubscriptionLifetime' "$ROADMAP" || ! rg -q 'E-006 \*\*T-633\*\*' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document component spike queue T-632 / E-006 T-633 (T-633)"
  exit 1
fi

if ! rg -q 'E-010 \*\*T-635\*\*' "$ROADMAP" || ! rg -q 'FormatterCodingFormatStyle \(removed\)' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document E-010 closed T-635 in spike queue (T-635)"
  exit 1
fi

if ! rg -q 'E-005 \*\*T-637\*\*' "$ROADMAP" || ! rg -q 'RegexValidationPattern \(removed\)' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document E-005 closed T-637 in spike queue (T-637)"
  exit 1
fi

if ! rg -q 'E-001 \*\*T-639\*\*' "$ROADMAP" || ! rg -q 'TransitionStorage.*\(removed\)' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document E-001 closed T-639 in spike queue (T-639)"
  exit 1
fi

if ! rg -q 'E-002 \*\*T-641\*\*' "$ROADMAP" || ! rg -q 'UserDefaultsPond.*suiteName' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document E-002 closed T-641 in spike queue (T-641)"
  exit 1
fi

if ! rg -q 'E-002b' "$ROADMAP" || ! rg -q 'KeychainAuthenticationPolicy' "$ROADMAP"; then
  echo "UNCHECKED_SENDABLE_ROADMAP must document E-002b closed T-643 (PondKey.Storage)"
  exit 1
fi

bucket_lines="$(rg 'Site buckets \(T-439\)' "$INVENTORY" "$ROADMAP" 2>/dev/null || true)"
if echo "$bucket_lines" | rg -q '2\+5\+7'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+7 (T-635)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+6'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+6 (T-637)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+5'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+5 (T-639)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+4'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+4 (T-641)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+3'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+3 (T-643)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+2'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+2 (T-660)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+1'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+1 (T-717)"
  exit 1
fi

if echo "$bucket_lines" | rg -q '2\+5\+8'; then
  echo "Sendable Site buckets (T-439) must not cite stale sum 2+5+8 (T-633)"
  exit 1
fi

roadmap_dependency_section="$(awk '/^## Dependency \/ live clients$/,/^## Components$/' "$ROADMAP")"
if echo "$roadmap_dependency_section" | rg -q 'CodingFormatStyle\+Formatter'; then
  echo "FormatterCodingFormatStyle belongs in Components table, not Dependency (T-577)"
  exit 1
fi
if echo "$roadmap_dependency_section" | rg -q 'AppPhaseClient\.swift'; then
  echo "AppPhase is resolved; remove from dependency active roadmap table (T-577)"
  exit 1
fi
dep_site_rows="$(echo "$roadmap_dependency_section" | rg 'Client\+Live(Delegate|Engine)?\.swift' || true)"
dep_site_count="$(echo "$dep_site_rows" | rg -c . || true)"
if [[ "${dep_site_count:-0}" -ne 1 ]]; then
  echo "Dependency roadmap table must list exactly 1 +Live @unchecked site (got ${dep_site_count:-0}; T-717)"
  exit 1
fi

if ! rg -q 'audit_dependency_unchecked_sendable_sites' "$MESH" || ! rg -q 'audit_sendable_primitives_sites' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must wire site inventory audits (T-430)"
  exit 1
fi

if ! rg -q 'T-578' "$MESH" || ! rg -q 'DEPENDENCY_PER_KEY_LIVE_SSOT' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must document per-key delegate mesh T-578"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$MESH" || ! rg -q 'T-446' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must link product gates T-446 (T-454)"
  exit 1
fi

if ! rg -q 'T-589' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite product-gate doc mesh T-589 (T-592)"
  exit 1
fi

if ! rg -q 'T-459' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite Cache P-002 routing T-459 (T-461)"
  exit 1
fi

if ! rg -q 'T-451' "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH must cite dependency P-003 routing T-451 (T-464)"
  exit 1
fi

if ! rg -q 'UNCHECKED_SENDABLE_SSOT_MESH' "$INVENTORY"; then
  echo "UNCHECKED_SENDABLE_INVENTORY.md must link UNCHECKED_SENDABLE_SSOT_MESH.md (T-307)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$INVENTORY" || ! rg -q 'T-446' "$INVENTORY"; then
  echo "UNCHECKED_SENDABLE_INVENTORY.md must link product gates T-446 (T-471)"
  exit 1
fi

if ! rg -q 'T-589' "$INVENTORY"; then
  echo "UNCHECKED_SENDABLE_INVENTORY.md must cite product-gate doc mesh T-589 (T-592)"
  exit 1
fi

if ! rg -q 'Enforced site inventories' "$INVENTORY" || ! rg -q 'T-422' "$INVENTORY" || ! rg -q 'T-425' "$INVENTORY"; then
  echo "UNCHECKED_SENDABLE_INVENTORY.md must document site inventories T-422/T-425 (T-439)"
  exit 1
fi

if ! rg -q 'audit_dependency_unchecked_sendable_sites' "$INVENTORY" || ! rg -q 'audit_sendable_primitives_sites' "$INVENTORY"; then
  echo "UNCHECKED_SENDABLE_INVENTORY.md must reference site inventory audits (T-439)"
  exit 1
fi

if ! rg -q "\\*\\*Total: $doc_count\\*\\*" "$MESH"; then
  echo "UNCHECKED_SENDABLE_SSOT_MESH.md must state Total: $doc_count (live=$live_count)"
  exit 1
fi

for hub in DEPENDENCY_UNCHECKED_SENDABLE SENDABLE_PRIMITIVES CACHE_COMPONENT POND_STORAGE COMBINE_COMPONENT VALIDATION_COMPONENT POPUP_COMPONENT FORMATTER_CODING_FORMAT_STYLE; do
  if ! rg -q "$hub" "$MESH"; then
    echo "UNCHECKED_SENDABLE_SSOT_MESH.md must reference $hub (T-307)"
    exit 1
  fi
done

echo "Unchecked Sendable inventory audit passed ($live_count annotations)."