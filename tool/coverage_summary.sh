#!/usr/bin/env bash
# Prints the line coverage (global and lib/features/*/domain) from an lcov file
# and FAILS (exit code 1) if it is below the minimums or there is no data.
#
# Minimums: 60 % global and 80 % domain (override with COVERAGE_GLOBAL_MIN and
# COVERAGE_DOMAIN_MIN). A domain with no lines yet shows "sin datos" and does
# not block.
#
# Generated code is not measured: *.g.dart, *.freezed.dart and
# lib/core/l10n/generated/.
#
# Usage: tool/coverage_summary.sh [path/to/lcov.info]
# Writes to $GITHUB_STEP_SUMMARY when defined, otherwise to stdout.

LCOV_FILE="${1:-coverage/lcov.info}"
OUT="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
GLOBAL_MIN="${COVERAGE_GLOBAL_MIN:-60}"
DOMAIN_MIN="${COVERAGE_DOMAIN_MIN:-80}"

if [ ! -s "$LCOV_FILE" ]; then
  {
    echo "### Coverage"
    echo
    echo "No coverage data: \`$LCOV_FILE\` is missing or empty."
  } >> "$OUT"
  exit 1
fi

# "global_hit global_found domain_hit domain_found", generated code left out.
read -r ALL_LH ALL_LF DOM_LH DOM_LF <<< "$(awk '
  /^SF:/ { file = substr($0, 4); next }
  /^LF:/ { lf = substr($0, 4) + 0; next }
  /^LH:/ { lh = substr($0, 4) + 0; next }
  /^end_of_record/ {
    generated = (file ~ /\.g\.dart$/ || file ~ /\.freezed\.dart$/ || file ~ /(^|\/)lib\/core\/l10n\/generated\//)
    if (!generated) {
      all_lf += lf; all_lh += lh
      if (file ~ /(^|\/)lib\/features\/[^\/]+\/domain\//) { dom_lf += lf; dom_lh += lh }
    }
    lf = 0; lh = 0; file = ""
  }
  END { printf "%d %d %d %d\n", all_lh, all_lf, dom_lh, dom_lf }
' "$LCOV_FILE")"

# below <hit> <found> <minimum>: succeeds when the percentage is under it.
# Integers only, so a figure exactly on the minimum is never rounded below it.
below() {
  [ $(($1 * 100)) -lt $(($3 * $2)) ]
}

# percent <hit> <found> <minimum>
percent() {
  if [ "$2" -eq 0 ]; then
    echo "sin datos"
  else
    awk -v h="$1" -v f="$2" 'BEGIN { printf "%.1f %% (%d/%d)", h * 100 / f, h, f }'
    if below "$1" "$2" "$3"; then echo " - below minimum"; fi
  fi
}

FAILED=0
if [ "$ALL_LF" -eq 0 ]; then
  FAILED=1
elif below "$ALL_LH" "$ALL_LF" "$GLOBAL_MIN"; then
  FAILED=1
fi
if [ "$DOM_LF" -gt 0 ] && below "$DOM_LH" "$DOM_LF" "$DOMAIN_MIN"; then
  FAILED=1
fi

{
  echo "### Coverage"
  echo
  if [ "$ALL_LF" -eq 0 ]; then
    echo "No coverage data: \`$LCOV_FILE\` has no measurable lines."
    echo
  fi
  echo "| Scope | Lines covered | Minimum |"
  echo "|---|---|---|"
  echo "| Global | $(percent "$ALL_LH" "$ALL_LF" "$GLOBAL_MIN") | $GLOBAL_MIN % |"
  echo "| lib/features/*/domain | $(percent "$DOM_LH" "$DOM_LF" "$DOMAIN_MIN") | $DOMAIN_MIN % |"
  echo
  echo "_Generated code (\`*.g.dart\`, \`*.freezed.dart\`, \`l10n/generated\`) is not measured._"
} >> "$OUT"

exit "$FAILED"
