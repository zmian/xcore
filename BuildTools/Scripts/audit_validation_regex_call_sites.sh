#!/usr/bin/env bash
# Budgets ValidationRule.regex overload usage for E-005 design spike (T-402).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/VALIDATION_COMPONENT.md"
SOURCES="$ROOT/Sources/Xcore"
rules_file="$SOURCES/Swift/Components/Validation/ValidationRule+Rules.swift"

expected_string_regex=2
expected_regex_overload_outside=0

if [[ ! -f "$DOC" || ! -f "$rules_file" ]]; then
  echo "VALIDATION_COMPONENT.md or ValidationRule+Rules.swift missing"
  exit 1
fi

for token in 'Call-site inventory' T-402; do
  if ! rg -q "$token" "$DOC"; then
    echo "VALIDATION_COMPONENT.md must document $token (T-402)"
    exit 1
  fi
done

if ! rg -q 'audit_validation_regex_call_sites' "$DOC"; then
  echo "VALIDATION_COMPONENT.md must reference audit_validation_regex_call_sites.sh"
  exit 1
fi

if rg -q 'RegexValidationPattern' "$rules_file"; then
  echo "RegexValidationPattern removed T-637 (E-005 closed)"
  exit 1
fi

if rg -q 'func regex<.*Regex<' "$rules_file" 2>/dev/null; then
  echo "ValidationRule.regex(Regex) must stay removed (T-637)"
  exit 1
fi

live_string=0
while IFS= read -r file; do
  count="$(rg -c '\.regex\("' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_string=$((live_string + count))
done < <(rg -l '\.regex\("' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_string" == "$expected_string_regex" ]] || {
  echo "Expected $expected_string_regex ValidationRule String .regex(\"…\") site(s); found $live_string"
  exit 1
}

# Typed Regex<Output> overload must not be called outside the rules file (holder definition).
live_regex_overload=0
while IFS= read -r file; do
  [[ "$file" == "$rules_file" ]] && continue
  if rg -q 'regex<|Regex<' "$file" 2>/dev/null; then
    if rg -q '\.regex\(' "$file" 2>/dev/null; then
      live_regex_overload=$((live_regex_overload + 1))
    fi
  fi
done < <(rg -l '\.regex\(' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_regex_overload" == "$expected_regex_overload_outside" ]] || {
  echo "Expected $expected_regex_overload_outside typed-regex .regex call file(s) outside rules; found $live_regex_overload"
  exit 1
}

if ! rg -q -F 'AddressSearchClient+Live.swift' "$DOC"; then
  echo "VALIDATION_COMPONENT.md must list AddressSearchClient+Live.swift"
  exit 1
fi

METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
doc_unchecked="$(awk -F'|' 'index($2, "@unchecked Sendable in Sources/Xcore") > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS")"
next_unchecked=$((doc_unchecked - 1))
arrow="**${doc_unchecked}→${next_unchecked}**"
if ! rg -qF "budget ${arrow}" "$DOC" && ! rg -qF "${arrow}" "$DOC"; then
  echo "VALIDATION_COMPONENT.md must cite reduction budget ${doc_unchecked}→${next_unchecked} (T-561)"
  exit 1
fi
if rg -q '18→17' "$DOC"; then
  echo "VALIDATION_COMPONENT.md must not cite stale budget 18→17 (T-561)"
  exit 1
fi

echo "Validation regex call-site audit passed ($live_string String site(s), E-005 spike documented)."