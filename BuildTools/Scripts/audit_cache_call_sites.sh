#!/usr/bin/env bash
# Budgets Cache<Key, Value> production instantiations for E-009 design spike (T-400).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/CACHE_COMPONENT.md"
SOURCES="$ROOT/Sources/Xcore"

expected_production=2

if [[ ! -f "$DOC" ]]; then
  echo "CACHE_COMPONENT.md missing"
  exit 1
fi

for token in 'Call-site inventory' T-400; do
  if ! rg -q "$token" "$DOC"; then
    echo "CACHE_COMPONENT.md must document $token (T-400)"
    exit 1
  fi
done

if ! rg -q 'audit_cache_call_sites' "$DOC"; then
  echo "CACHE_COMPONENT.md must reference audit_cache_call_sites.sh"
  exit 1
fi

if ! rg -q 'PRODUCT_GATES' "$DOC" || ! rg -q 'T-446' "$DOC"; then
  echo "CACHE_COMPONENT.md must link product gates T-446 (T-459)"
  exit 1
fi

if ! rg -q 'T-589' "$DOC"; then
  echo "CACHE_COMPONENT.md must cite product-gate doc mesh T-589 (T-594)"
  exit 1
fi

cache_type_file="$SOURCES/Swift/Components/Cache/Cache.swift"

live_production=0
while IFS= read -r file; do
  [[ "$file" == "$cache_type_file" ]] && continue
  count="$(rg -c '= Cache<' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_production=$((live_production + count))
done < <(rg -l '= Cache<' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_production" == "$expected_production" ]] || {
  echo "Expected $expected_production Cache< site(s) in Sources/Xcore; found $live_production"
  exit 1
}

for required in \
  'Date+LegacyFormatStyle.swift' \
  'ImageFetcher+Default.swift'
do
  if ! rg -q -F "$required" "$DOC"; then
    echo "CACHE_COMPONENT.md must list $required"
    exit 1
  fi
done

echo "Cache call-site audit passed ($live_production production site(s), E-009 spike documented)."