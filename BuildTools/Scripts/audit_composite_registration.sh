#!/usr/bin/env bash
# Enforces ADR 0004 composite init dedupe and add() duplicate guards.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/COMPOSITE_REGISTRATION.md"

if [[ ! -f "$DOC" ]]; then
  echo "Missing docs/architecture/COMPOSITE_REGISTRATION.md"
  exit 1
fi

if ! rg -q 'audit_composite_registration' "$DOC"; then
  echo "COMPOSITE_REGISTRATION.md must reference audit_composite_registration.sh"
  exit 1
fi

if ! rg -q 'CompositeImageTransform' "$DOC"; then
  echo "COMPOSITE_REGISTRATION.md must document CompositeImageTransform exception"
  exit 1
fi

if ! rg -q 'LAYOUT_INDEXES' "$DOC"; then
  echo "COMPOSITE_REGISTRATION.md must link LAYOUT_INDEXES.md (T-237)"
  exit 1
fi

if ! rg -q 'COMPOSITE_SSOT_MESH' "$DOC"; then
  echo "COMPOSITE_REGISTRATION.md must link COMPOSITE_SSOT_MESH.md (T-312)"
  exit 1
fi

if ! rg -q 'DEPENDENCY_REGISTRY' "$DOC"; then
  echo "COMPOSITE_REGISTRATION.md must link DEPENDENCY_REGISTRY boundary (T-366)"
  exit 1
fi

if ! awk '/^## Event bus/,/^## Enforcement/' "$DOC" | rg -q 'ADR 0002'; then
  echo "COMPOSITE_REGISTRATION.md Event bus section must cite ADR 0002 (T-385)"
  exit 1
fi
if ! awk '/^## Event bus/,/^## Enforcement/' "$DOC" | rg -q 'not ADR 0004'; then
  echo "COMPOSITE_REGISTRATION.md Event bus section must distinguish from ADR 0004 (T-385)"
  exit 1
fi

for layer_doc in FEATURE_FLAG_COMPONENT ANALYTICS_COMPONENT UIImage_COMPONENT; do
  if ! rg -q "$layer_doc" "$DOC"; then
    echo "COMPOSITE_REGISTRATION.md must link ${layer_doc}.md (T-310–T-312)"
    exit 1
  fi
done

declare -a composites=(
  "Sources/Xcore/Cocoa/Components/UIImage/ImageFetcher/ImageFetcher+Composite.swift"
  "Sources/Xcore/Swift/Components/FeatureFlag/Core/Providers/FeatureFlagProvider+Composite.swift"
  "Sources/Xcore/Swift/Components/Analytics/Analytics.swift"
)

for rel in "${composites[@]}"; do
  path="$ROOT/$rel"
  if [[ ! -f "$path" ]]; then
    echo "Missing composite file: $rel"
    exit 1
  fi
  if ! rg -q 'uniqued\(\\\.id\)' "$path"; then
    echo "Missing init dedupe uniqued(\\.id) in $rel (ADR 0004)."
    exit 1
  fi
  if ! rg -q 'contains\(where:.*\.id' "$path"; then
    echo "Missing add() duplicate-id guard in $rel (ADR 0004)."
    exit 1
  fi
done

exception="$ROOT/Sources/Xcore/Cocoa/Components/UIImage/ImageTransform/ImageTransform+Composite.swift"
if [[ -f "$exception" ]] && rg -q 'uniqued\(\\\.id\)' "$exception"; then
  echo "CompositeImageTransform must not dedupe inits by id (ADR 0004 exception)."
  exit 1
fi

MESH="$ROOT/docs/architecture/COMPOSITE_SSOT_MESH.md"
if [[ -f "$MESH" ]] && rg -q 'Manual dedupe in `register`' "$MESH"; then
  echo "COMPOSITE_SSOT_MESH.md must document Analytics init uniqued (T-349)"
  exit 1
fi

declare -a composite_tests=(
  "Tests/XcoreTests/Components/FeatureFlagTests.swift:compositeInitDeduplicatesProvidersWithSameId"
  "Tests/XcoreTests/ImageFetcherCompositeTests.swift:initDeduplicatesFetchersWithSameId"
  "Tests/XcoreTests/AnalyticsTests.swift:initDeduplicatesProvidersWithSameId"
)

for entry in "${composite_tests[@]}"; do
  rel="${entry%%:*}"
  test_name="${entry#*:}"
  path="$ROOT/$rel"
  if ! rg -q "func $test_name" "$path"; then
    echo "Missing composite init dedupe test $test_name in $rel (T-349)"
    exit 1
  fi
done

if ! rg -q 'initDeduplicatesProvidersWithSameId' "$DOC"; then
  echo "COMPOSITE_REGISTRATION.md must document Analytics init dedupe test (T-349)"
  exit 1
fi

FEATURE_FLAG_DOC="$ROOT/docs/architecture/FEATURE_FLAG_COMPONENT.md"
if [[ -f "$FEATURE_FLAG_DOC" ]] && rg -q 'Manual `id` check in `register`' "$FEATURE_FLAG_DOC"; then
  echo "FEATURE_FLAG_COMPONENT.md must document Analytics init uniqued (T-351)"
  exit 1
fi

declare -a component_test_docs=(
  "FEATURE_FLAG_COMPONENT.md:compositeInitDeduplicatesProvidersWithSameId"
  "ANALYTICS_COMPONENT.md:initDeduplicatesProvidersWithSameId"
  "UIImage_COMPONENT.md:initDeduplicatesFetchersWithSameId"
)

for entry in "${component_test_docs[@]}"; do
  doc_name="${entry%%:*}"
  test_name="${entry#*:}"
  doc_path="$ROOT/docs/architecture/$doc_name"
  if [[ ! -f "$doc_path" ]] || ! rg -q "$test_name" "$doc_path"; then
    echo "${doc_name} must cite init dedupe test ${test_name} (T-352)"
    exit 1
  fi
done

MESH="$ROOT/docs/architecture/COMPOSITE_SSOT_MESH.md"
if [[ -f "$MESH" ]] && ! rg -q 'Regression tests' "$MESH"; then
  echo "COMPOSITE_SSOT_MESH.md must document regression test cross-links (T-352)"
  exit 1
fi

if [[ -f "$MESH" ]] && { ! rg -q 'ADR 0002' "$MESH" || ! rg -q 'not ADR 0004' "$MESH"; }; then
  echo "COMPOSITE_SSOT_MESH.md must distinguish EventsClient from ADR 0004 (T-381)"
  exit 1
fi

echo "Composite registration audit passed (ADR 0004)."