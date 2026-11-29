#!/usr/bin/env bash
# Budgets FormatterCodingFormatStyle factory usage for E-010 design spike (T-404).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DOC="$ROOT/docs/architecture/FORMATTER_CODING_FORMAT_STYLE.md"
SOURCES="$ROOT/Sources/Xcore"
TESTS="$ROOT/Tests/XcoreTests"
implementation="$SOURCES/Swift/Extensions/Codable/FormatStyle/CodingFormatStyle+Formatter.swift"

expected_production=0
expected_tests=2

if [[ ! -f "$DOC" || ! -f "$implementation" ]]; then
  echo "FORMATTER_CODING_FORMAT_STYLE.md or CodingFormatStyle+Formatter.swift missing"
  exit 1
fi

for token in 'Call-site inventory' T-404; do
  if ! rg -q "$token" "$DOC"; then
    echo "FORMATTER_CODING_FORMAT_STYLE.md must document $token (T-404)"
    exit 1
  fi
done

if ! rg -q 'audit_formatter_coding_call_sites' "$DOC"; then
  echo "FORMATTER_CODING_FORMAT_STYLE.md must reference audit_formatter_coding_call_sites.sh"
  exit 1
fi

if ! rg -q 'FormatterCodingFormatStyle<Output>: CodingFormatStyle, @unchecked Sendable' "$implementation"; then
  echo "FormatterCodingFormatStyle must remain @unchecked Sendable (E-010)"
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
  echo "FORMATTER_CODING_FORMAT_STYLE.md must list CodingFormatStyleTests.swift"
  exit 1
fi

echo "Formatter coding call-site audit passed ($live_production production, $live_tests test; E-010 spike)."