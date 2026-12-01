#!/usr/bin/env bash
# Ensures GOVERNANCE_METRICS.md matches live inventory totals.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
POLICY="$ROOT/docs/architecture/TEST_CI_POLICY.md"
SOURCES="$ROOT/Sources/Xcore"

expected_metric() {
  local label="$1"
  awk -F'|' -v lbl="$label" 'index($2, lbl) > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS"
}

audit_scripts="$(rg -o 'audit_[a-z0-9_]+\.sh' "$ROOT/Makefile" | sort -u | wc -l | tr -d ' ')"
doc_audits="$(expected_metric "Architecture audit scripts")"
[[ "$audit_scripts" == "$doc_audits" ]] || {
  echo "Architecture audit scripts: Makefile $audit_scripts, GOVERNANCE_METRICS $doc_audits"
  exit 1
}

if rg -q 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  unsafe_live="$(rg -c 'nonisolated\(unsafe\)' "$SOURCES" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
else
  unsafe_live=0
fi
doc_unsafe="$(expected_metric 'nonisolated(unsafe) in Sources/Xcore')"
[[ "$unsafe_live" == "$doc_unsafe" ]] || {
  echo "nonisolated(unsafe): live $unsafe_live, GOVERNANCE_METRICS $doc_unsafe"
  exit 1
}

if rg -q '@unchecked Sendable' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  unchecked_live="$(rg -c '@unchecked Sendable' "$SOURCES" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
else
  unchecked_live=0
fi
doc_unchecked="$(expected_metric '@unchecked Sendable in Sources/Xcore')"
[[ "$unchecked_live" == "$doc_unchecked" ]] || {
  echo "@unchecked Sendable: live $unchecked_live, GOVERNANCE_METRICS $doc_unchecked"
  exit 1
}

warning_live=0
if rg -q '#warning' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  warning_live="$(rg -c '#warning' "$SOURCES" --glob '*.swift' | awk -F: '{s+=$2} END {print s+0}')"
fi
doc_warning="$(expected_metric '#warning in Sources/Xcore')"
[[ "$warning_live" == "$doc_warning" ]] || {
  echo "#warning count: live $warning_live, GOVERNANCE_METRICS $doc_warning"
  exit 1
}

for pair in \
  "Production dependency keys:DEPENDENCY_REGISTRY.md:Total:" \
  "Swift/Components domains:COMPONENT_INDEX.md:Total:" \
  "SwiftUI/Components domains:SWIFTUI_COMPONENT_INDEX.md:Total:" \
  "Cocoa/Components domains:COCOA_COMPONENT_INDEX.md:Total:" \
  "Swift/Helpers files:HELPERS_INDEX.md:Total:" \
  "Swift/Protocols files:SWIFT_PROTOCOLS_INDEX.md:Total:" \
  "Swift/PropertyWrappers files:SWIFT_PROPERTY_WRAPPERS_INDEX.md:Total:" \
  "Swift/Extensions domains:EXTENSIONS_INDEX.md:Total:" \
  "Swift/Dependencies subfolders:DEPENDENCY_LAYOUT.md:Total subfolders:" \
  "Cocoa/Extensions folders:COCOA_EXTENSIONS_INDEX.md:Total:" \
  "SwiftUI/Extensions folders:SWIFTUI_EXTENSIONS_INDEX.md:Total:" \
  "Swift/Components root primitives:COMPONENT_INDEX.md:Root:" \
  "SwiftUI/Components root primitives:SWIFTUI_COMPONENT_INDEX.md:Root:" \
  "Cocoa/Components root primitives:COCOA_COMPONENT_INDEX.md:Root:"; do
  IFS=':' read -r label file marker <<< "$pair"
  doc_path="$ROOT/docs/architecture/$file"
  if [[ "$marker" == "Total subfolders" ]]; then
    live="$(rg -o 'Total subfolders: [0-9]+' "$doc_path" | head -1 | rg -o '[0-9]+')"
  elif [[ "$marker" == "Root" ]]; then
    live="$(awk '/^## Root primitives/,/^Add a row/' "$doc_path" | rg -o 'Total: [0-9]+' | head -1 | rg -o '[0-9]+' || true)"
  else
    live="$(rg -o 'Total: [0-9]+' "$doc_path" | head -1 | rg -o '[0-9]+')"
  fi
  doc="$(expected_metric "$label")"
  [[ "$live" == "$doc" ]] || {
    echo "$label: $file says $live, GOVERNANCE_METRICS $doc"
    exit 1
  }
done

ext_root_live="$(rg -o 'Root files: [0-9]+' "$ROOT/docs/architecture/EXTENSIONS_INDEX.md" | head -1 | rg -o '[0-9]+')"
ext_root_doc="$(expected_metric 'Swift/Extensions root files')"
[[ "$ext_root_live" == "$ext_root_doc" ]] || {
  echo "Swift/Extensions root files: EXTENSIONS_INDEX $ext_root_live, GOVERNANCE_METRICS $ext_root_doc"
  exit 1
}

for pair in \
  "Cocoa/Extensions root files:COCOA_EXTENSIONS_INDEX.md:Root" \
  "SwiftUI/Extensions root files:SWIFTUI_EXTENSIONS_INDEX.md:Root" \
  "Cocoa/Blocks files:COCOA_SUPPORTING_INDEX.md:Blocks" \
  "Cocoa/Protocols files:COCOA_SUPPORTING_INDEX.md:Protocols"; do
  IFS=':' read -r label file marker <<< "$pair"
  doc_path="$ROOT/docs/architecture/$file"
  if [[ "$marker" == "Blocks" ]]; then
    live="$(rg -o 'Blocks files: [0-9]+' "$doc_path" | head -1 | rg -o '[0-9]+')"
  elif [[ "$marker" == "Protocols" ]]; then
    live="$(rg -o 'Protocols files: [0-9]+' "$doc_path" | head -1 | rg -o '[0-9]+')"
  else
    live="$(rg -o 'Root files: [0-9]+' "$doc_path" | head -1 | rg -o '[0-9]+')"
  fi
  doc="$(expected_metric "$label")"
  [[ "$live" == "$doc" ]] || {
    echo "$label: $file says $live, GOVERNANCE_METRICS $doc"
    exit 1
  }
done

mesh_doc="$ROOT/docs/architecture/COMPONENT_DOMAIN_SSOT_MESH.md"
swiftui_ssot_doc="$(rg -o 'Deep docs: [0-9]+' "$mesh_doc" | head -1 | rg -o '[0-9]+' || true)"
swiftui_ssot_min="$(expected_metric 'SwiftUI/Components domain SSOT docs (min)')"
[[ -n "$swiftui_ssot_doc" && "$swiftui_ssot_doc" == "$swiftui_ssot_min" ]] || {
  echo "SwiftUI component SSOT doc minimum: mesh $swiftui_ssot_doc, GOVERNANCE_METRICS $swiftui_ssot_min"
  exit 1
}

root_hub="$ROOT/docs/architecture/COMPONENT_ROOT_PRIMITIVES_INDEX.md"
root_total_doc="$(expected_metric 'Component root primitives (all layers)')"
root_total_live="$(( $(awk '/^## Root primitives/,/^Place new/' "$ROOT/docs/architecture/COMPONENT_INDEX.md" | rg -o 'Total: [0-9]+' | head -1 | rg -o '[0-9]+') + $(awk '/^## Root primitives/,/^Add a row/' "$ROOT/docs/architecture/SWIFTUI_COMPONENT_INDEX.md" | rg -o 'Total: [0-9]+' | head -1 | rg -o '[0-9]+') + $(awk '/^## Root primitives/,/^## Sibling/' "$ROOT/docs/architecture/COCOA_COMPONENT_INDEX.md" | rg -o 'Total: [0-9]+' | head -1 | rg -o '[0-9]+') ))"
if ! rg -q "Total: ${root_total_live}" "$root_hub"; then
  echo "COMPONENT_ROOT_PRIMITIVES_INDEX.md must show Total: $root_total_live (T-332)"
  exit 1
fi
[[ "$root_total_live" == "$root_total_doc" ]] || {
  echo "Component root primitives total: indexes sum $root_total_live, GOVERNANCE_METRICS $root_total_doc"
  exit 1
}

imports_doc="$ROOT/docs/architecture/LAYER_IMPORTS.md"
cocoa_allow="$(rg -o 'Allowlist count: [0-9]+' "$imports_doc" | sed -n '1p' | rg -o '[0-9]+')"
swift_allow="$(rg -o 'Allowlist count: [0-9]+' "$imports_doc" | sed -n '2p' | rg -o '[0-9]+')"
doc_cocoa="$(expected_metric 'Cocoa→SwiftUI allowlist')"
doc_swift="$(expected_metric 'Swift/Components→UIKit allowlist')"
[[ "$cocoa_allow" == "$doc_cocoa" && "$swift_allow" == "$doc_swift" ]] || {
  echo "Layer import allowlists out of sync with GOVERNANCE_METRICS.md"
  exit 1
}

compile_live="$(
  rg -l '#if !CI' "$ROOT/Tests" --glob '*.swift' 2>/dev/null | wc -l | tr -d ' '
)"
doc_compile="$(expected_metric 'compile-excluded test suites')"
policy_compile="$(rg -o 'Compile-excluded suites: [0-9]+' "$POLICY" | head -1 | rg -o '[0-9]+' || true)"
[[ "$compile_live" == "$doc_compile" && "$doc_compile" == "$policy_compile" ]] || {
  echo "Compile-excluded suites: live $compile_live, GOVERNANCE_METRICS $doc_compile, TEST_CI_POLICY $policy_compile"
  exit 1
}

runtime_live="$(
  rg -c 'disabled\(if: TestEnvironment\.isCI' "$ROOT/Tests" --glob '*.swift' 2>/dev/null \
    | rg -v 'LiveAddressSearchClientTests\.swift' \
    | awk -F: '{s+=$2} END {print s+0}'
)"
doc_runtime="$(expected_metric 'Runtime CI test skips')"
policy_runtime="$(rg -o 'Runtime CI skips: [0-9]+' "$POLICY" | head -1 | rg -o '[0-9]+' || true)"
[[ "$runtime_live" == "$doc_runtime" && "$doc_runtime" == "$policy_runtime" ]] || {
  echo "Runtime CI skips: live $runtime_live, GOVERNANCE_METRICS $doc_runtime, TEST_CI_POLICY $policy_runtime"
  exit 1
}

serialized_live="$(
  rg -l '@Suite\(\.serialized\)' "$ROOT/Tests" --glob '*.swift' 2>/dev/null | wc -l | tr -d ' '
)"
doc_serialized="$(expected_metric 'Serialized Swift Testing suites')"
policy_serialized="$(rg -o 'Serialized suites: [0-9]+' "$POLICY" | head -1 | rg -o '[0-9]+' || true)"
[[ "$serialized_live" == "$doc_serialized" && "$doc_serialized" == "$policy_serialized" ]] || {
  echo "Serialized suites: live $serialized_live, GOVERNANCE_METRICS $doc_serialized, TEST_CI_POLICY $policy_serialized"
  exit 1
}

if ! rg -q 'LAYOUT_INDEXES' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must link LAYOUT_INDEXES.md (T-242)"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$METRICS" || ! rg -q 'T-446' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must reference PRODUCT_GATES T-446 (T-474)"
  exit 1
fi

if ! rg -q 'T-589' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must cite product-gate doc mesh T-589 (T-593)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$METRICS" || ! rg -q 'T-439' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must document Sendable site buckets 1\+5\+1 (T-664)"
  exit 1
fi

if rg -q '2\+5\+7' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+7 (T-635)"
  exit 1
fi

if rg -q '2\+5\+6' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+6 (T-637)"
  exit 1
fi

if rg -q '2\+5\+5' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+5 (T-639)"
  exit 1
fi

if rg -q '2\+5\+4' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+4 (T-641)"
  exit 1
fi

if rg -q '2\+5\+3' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+3 (T-643)"
  exit 1
fi

if ! rg -q '1\+5\+1' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must cite Sendable bucket sum 1+5+1 (T-664)"
  exit 1
fi

if rg -q '2\+5\+1' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+1 (T-664)"
  exit 1
fi

if rg -q '2\+5\+2' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 2+5+2 (T-660)"
  exit 1
fi

if rg -q '5\+5\+8' "$METRICS"; then
  echo "GOVERNANCE_METRICS.md must not cite stale Sendable bucket sum 5+5+8 (T-568)"
  exit 1
fi

ARCH="$ROOT/docs/architecture"
for stale_doc in \
  COMBINE_COMPONENT.md \
  VALIDATION_COMPONENT.md \
  POPUP_COMPONENT.md \
  CACHE_COMPONENT.md \
  FORMATTER_CODING_FORMAT_STYLE.md; do
  path="$ARCH/$stale_doc"
  [[ -f "$path" ]] || continue
  if rg -q '18→17' "$path" || rg -q '18 → 17' "$path"; then
    echo "$stale_doc must not cite stale Sendable budget 18→17 (T-563)"
    exit 1
  fi
done

echo "Governance metrics audit passed."