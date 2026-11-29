#!/usr/bin/env bash
# Ensures SWIFTUI_COMPONENT_INDEX.md matches SwiftUI/Components domain folders.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
INDEX="$ROOT/docs/architecture/SWIFTUI_COMPONENT_INDEX.md"
COMPONENTS="$ROOT/Sources/Xcore/SwiftUI/Components"

live_count="$(find "$COMPONENTS" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
doc_count="$(rg -o 'Total: [0-9]+' "$INDEX" | head -1 | rg -o '[0-9]+' || true)"

if [[ -z "$doc_count" ]]; then
  echo "Could not read Total from SWIFTUI_COMPONENT_INDEX.md"
  exit 1
fi

if [[ "$live_count" != "$doc_count" ]]; then
  echo "SwiftUI component index out of date: $live_count folder(s), index says $doc_count"
  exit 1
fi

table_rows="$(rg '^\| `[^`]+` \|' "$INDEX" | wc -l | tr -d ' ')"
if [[ "$table_rows" != "$doc_count" ]]; then
  echo "SWIFTUI_COMPONENT_INDEX.md table has $table_rows rows, Total says $doc_count"
  exit 1
fi

if ! rg -q 'POND_STORAGE' "$INDEX"; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link POND_STORAGE.md (Pond domain)"
  exit 1
fi

if ! rg -q 'SPACING_SCALE' "$INDEX"; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link SPACING_SCALE.md (Theme domain)"
  exit 1
fi

if ! rg -q 'COMPONENT_INDEXES' "$INDEX"; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link COMPONENT_INDEXES.md hub"
  exit 1
fi

if ! rg -q 'POPUP_COMPONENT' "$INDEX"; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link POPUP_COMPONENT.md (Popup domain / T-300)"
  exit 1
fi

if ! rg -q 'THEME_COMPONENT' "$INDEX"; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link THEME_COMPONENT.md (Theme domain / T-308)"
  exit 1
fi

if ! rg -q 'DATA_STATUS_COMPONENT' "$INDEX"; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link DATA_STATUS_COMPONENT.md (DataStatusView / T-314)"
  exit 1
fi

for domain_doc in ENVIRONMENT_COMPONENT SHEETS_COMPONENT WEBVIEW_COMPONENT DEVICE_COMPONENT LIST_COMPONENT BUTTON_COMPONENT PAGEVIEW_COMPONENT LABEL_COMPONENT TOGGLE_COMPONENT READERS_COMPONENT DYNAMIC_TEXTFIELD_COMPONENT LABELED_CONTENT_COMPONENT PROGRESSVIEW_STYLE_COMPONENT COVER_VIEWS_COMPONENT INTERNAL_VIEWS_COMPONENT SHAPES_COMPONENT TOOLBAR_CONTENT_COMPONENT; do
  if ! rg -q "$domain_doc" "$INDEX"; then
    echo "SWIFTUI_COMPONENT_INDEX.md must link ${domain_doc}.md"
    exit 1
  fi
done

deep_links="$(rg '(_COMPONENT\.md|POND_STORAGE\.md)' "$INDEX" | wc -l | tr -d ' ')"
min_deep=21
if [[ "$deep_links" -lt "$min_deep" ]]; then
  echo "SWIFTUI_COMPONENT_INDEX.md must link at least $min_deep domain SSOT docs (got $deep_links; T-325)"
  exit 1
fi

echo "SwiftUI component index audit passed ($live_count domains)."