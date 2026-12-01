#!/usr/bin/env bash
# Ensures AUDIT_INDEX.md lists exactly the scripts wired in Makefile audit-architecture.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
MAKEFILE="$ROOT/Makefile"
INDEX="$ROOT/docs/architecture/AUDIT_INDEX.md"

makefile_scripts=()
while IFS= read -r line; do
  makefile_scripts+=("$line")
done < <(rg -o 'audit_[a-z0-9_]+\.sh' "$MAKEFILE" | sort -u)
index_scripts=()
while IFS= read -r line; do
  index_scripts+=("$line")
done < <(rg -o 'audit_[a-z0-9_]+\.sh' "$INDEX" | sort -u)

missing_in_index=()
for script in "${makefile_scripts[@]}"; do
  if ! printf '%s\n' "${index_scripts[@]}" | rg -q "^${script}$"; then
    missing_in_index+=("$script")
  fi
  if [[ ! -f "$ROOT/BuildTools/Scripts/$script" ]]; then
    echo "Missing script: BuildTools/Scripts/$script"
    exit 1
  fi
done

if ((${#missing_in_index[@]} > 0)); then
  echo "Makefile audit scripts not documented in AUDIT_INDEX.md:"
  printf '  %s\n' "${missing_in_index[@]}"
  exit 1
fi

extra_in_index=()
for script in "${index_scripts[@]}"; do
  if ! printf '%s\n' "${makefile_scripts[@]}" | rg -q "^${script}$"; then
    extra_in_index+=("$script")
  fi
done

if ((${#extra_in_index[@]} > 0)); then
  echo "AUDIT_INDEX.md documents scripts not wired in Makefile:"
  printf '  %s\n' "${extra_in_index[@]}"
  exit 1
fi

if ! rg -q '1\+5\+1' "$INDEX" || ! rg -q 'T-439' "$INDEX"; then
  echo "AUDIT_INDEX.md must cite Sendable site buckets T-439 1\+5\+1 (T-660)"
  exit 1
fi

if rg -q 'audit_dependency_unchecked_sendable_sites\.sh` \(\*\*2\*\*' "$INDEX" || \
   rg -q 'audit_dependency_unchecked_sendable_sites\.sh` \(\*\*2\*\*,' "$INDEX"; then
  echo "AUDIT_INDEX must cite 1 dependency @unchecked site post T-717 (T-726)"
  exit 1
fi

if ! rg -q 'T-730' "$INDEX" || ! rg -q 'fromCompletionDisplayStrings' "$INDEX"; then
  echo "AUDIT_INDEX must document T-730/T-731 ci_holds mesh (T-732)"
  exit 1
fi
if ! rg -q 'audit_dependency_unchecked_sendable_sites\.sh` \(\*\*1\*\*' "$INDEX"; then
  echo "AUDIT_INDEX must document dependency site audit budget 1 (T-726)"
  exit 1
fi

if ! rg -q 'T-578' "$INDEX" || ! rg -q 'T-578–T-584' "$INDEX"; then
  echo "AUDIT_INDEX.md must document delegate doc mesh T-578–T-584 (T-583)"
  exit 1
fi

if ! rg -q 'T-587' "$INDEX" || ! rg -q 'T-589' "$INDEX"; then
  echo "AUDIT_INDEX.md must document product-gate doc mesh T-587–T-589 (T-590)"
  exit 1
fi

if ! rg -q 'LiveDelegate' "$INDEX" || ! rg -q 'T-603' "$INDEX"; then
  echo "AUDIT_INDEX.md must document +LiveDelegate layout enforcement T-603 (T-604)"
  exit 1
fi

if ! rg -q 'T-748' "$INDEX" || ! rg -q 'T-752' "$INDEX"; then
  echo "AUDIT_INDEX must document macOS proof T-748/T-752 (T-758)"
  exit 1
fi

echo "Audit index catalog passed (${#makefile_scripts[@]} scripts)."