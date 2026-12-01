#!/usr/bin/env bash
# Guards removed FormatterCodingFormatStyle (E-010 closed T-635).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/FORMATTER_CODING_FORMAT_STYLE.md"
SOURCES="$ROOT/Sources/Xcore"
TESTS="$ROOT/Tests/XcoreTests"
implementation="$SOURCES/Swift/Extensions/Codable/FormatStyle/CodingFormatStyle+Formatter.swift"

expected_production=0
expected_tests=0

if [[ ! -f "$DOC" ]]; then
  echo "FORMATTER_CODING_FORMAT_STYLE.md missing"
  exit 1
fi

if [[ -f "$implementation" ]]; then
  echo "CodingFormatStyle+Formatter.swift must stay deleted after T-635"
  exit 1
fi

for token in T-635 'String map' E-010; do
  if ! rg -q "$token" "$DOC"; then
    echo "FORMATTER_CODING_FORMAT_STYLE.md must document $token (T-635)"
    exit 1
  fi
done

if ! rg -q 'audit_formatter_coding_call_sites' "$DOC"; then
  echo "FORMATTER_CODING_FORMAT_STYLE.md must reference audit_formatter_coding_call_sites.sh"
  exit 1
fi

if rg -q 'FormatterCodingFormatStyle' "$SOURCES" --glob '*.swift' 2>/dev/null; then
  echo "Sources must not define FormatterCodingFormatStyle (T-635)"
  exit 1
fi

live_production=0
while IFS= read -r file; do
  count="$(rg -c 'format: \.formatter\(' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_production=$((live_production + count))
done < <(rg -l 'format: \.formatter\(' "$SOURCES" --glob '*.swift' 2>/dev/null || true)

[[ "$live_production" == "$expected_production" ]] || {
  echo "Expected $expected_production production format: .formatter(…) site(s); found $live_production"
  exit 1
}

live_tests=0
while IFS= read -r file; do
  count="$(rg -c 'format: \.formatter\(' "$file" 2>/dev/null | awk -F: '{print $NF}' || echo 0)"
  live_tests=$((live_tests + count))
done < <(rg -l 'format: \.formatter\(' "$TESTS" --glob '*.swift' 2>/dev/null || true)

[[ "$live_tests" == "$expected_tests" ]] || {
  echo "Expected $expected_tests test format: .formatter(…) site(s); found $live_tests"
  exit 1
}

if ! rg -q -F 'CodingFormatStyleTests.swift' "$DOC"; then
  echo "FORMATTER_CODING_FORMAT_STYLE.md must reference CodingFormatStyleTests.swift"
  exit 1
fi

METRICS="$ROOT/docs/architecture/GOVERNANCE_METRICS.md"
doc_unchecked="$(awk -F'|' 'index($2, "@unchecked Sendable in Sources/Xcore") > 0 {gsub(/^ +| +$/, "", $3); print $3; exit}' "$METRICS")"
next_unchecked=$((doc_unchecked - 1))
if ! rg -qF "**${doc_unchecked}→${next_unchecked}**" "$DOC"; then
  echo "FORMATTER_CODING_FORMAT_STYLE.md must cite reduction budget ${doc_unchecked}→${next_unchecked} (T-649)"
  exit 1
fi

echo "Formatter coding call-site audit passed ($live_production production, $live_tests test; E-010 removed T-635)."