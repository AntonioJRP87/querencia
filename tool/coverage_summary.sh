#!/usr/bin/env bash
# Prints the line coverage (global and lib/features/*/domain) from an lcov file.
# Informational only: it always exits with code 0 (the threshold is not enforced yet).
# Usage: tool/coverage_summary.sh [path/to/lcov.info]
# Writes to $GITHUB_STEP_SUMMARY when defined, otherwise to stdout.

LCOV_FILE="${1:-coverage/lcov.info}"
OUT="${GITHUB_STEP_SUMMARY:-/dev/stdout}"

if [ -s "$LCOV_FILE" ]; then
  RESULT=$(awk '
    /^SF:/ { file = substr($0, 4); next }
    /^LF:/ { lf = substr($0, 4) + 0; next }
    /^LH:/ { lh = substr($0, 4) + 0; next }
    /^end_of_record/ {
      all_lf += lf; all_lh += lh
      if (file ~ /(^|\/)lib\/features\/[^\/]+\/domain\//) { dom_lf += lf; dom_lh += lh }
      lf = 0; lh = 0; file = ""
    }
    END { printf "%d %d %d %d\n", all_lh, all_lf, dom_lh, dom_lf }
  ' "$LCOV_FILE")
  read -r ALL_LH ALL_LF DOM_LH DOM_LF <<< "$RESULT"
else
  ALL_LH=0; ALL_LF=0; DOM_LH=0; DOM_LF=0
fi

# percent <hit> <found> <target>
percent() {
  if [ "$2" -eq 0 ]; then
    echo "sin datos"
  else
    awk -v h="$1" -v f="$2" -v t="$3" 'BEGIN {
      p = h * 100 / f
      printf "%.1f %% (%d/%d)%s", p, h, f, (p < t ? " - below target" : "")
    }'
  fi
}

{
  echo "### Coverage"
  echo
  echo "| Scope | Lines covered | Target |"
  echo "|---|---|---|"
  echo "| Global | $(percent "$ALL_LH" "$ALL_LF" 60) | 60 % |"
  echo "| lib/features/*/domain | $(percent "$DOM_LH" "$DOM_LF" 80) | 80 % |"
  echo
  echo "_Informational only: the targets do not fail the build yet._"
} >> "$OUT"

exit 0
