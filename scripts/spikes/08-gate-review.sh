#!/usr/bin/env bash
# Spike 8. Reads local result files. Does not choose go or no-go.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p local/results
memo=local/results/gate-memo.md
{
  echo "# P0 gate draft"
  echo
  echo "This draft is not the decision."
  echo "You write docs/P0-results.md and you say go or no-go for P1."
  echo "The spec does not name the metric for the words: within 1 point."
  echo
} >"$memo"
missing=0
for spec in \
  "01|local/results/spike-01.txt" \
  "02|local/results/spike-02.txt" \
  "03-native|local/results/spike-03-native.txt" \
  "03-wsl|local/results/spike-03-wsl.txt" \
  "04|local/results/spike-04.txt" \
  "05|local/results/spike-05.txt" \
  "06|local/results/spike-06.txt" \
  "07|local/results/spike-07.txt"
do
  id="${spec%%|*}"
  file="${spec#*|}"
  if [[ ! -f "$file" ]]; then
    echo "- Spike $id: MISSING ($file)" >>"$memo"
    missing=$((missing + 1))
    continue
  fi
  status="$(awk -F': ' '$1=="status" {print $2; exit}' "$file")"
  case "$status" in
    PASS|FAIL)
      echo "- Spike $id: $status" >>"$memo"
      ;;
    *)
      echo "- Spike $id: INCOMPLETE ($status)" >>"$memo"
      missing=$((missing + 1))
      ;;
  esac
done
echo >>"$memo"
if [[ "$missing" -eq 0 ]]; then
  echo "Every listed file is PASS or FAIL. You still choose go or no-go." >>"$memo"
else
  echo "Incomplete files: $missing. Do not choose go while a spike file is incomplete unless you accept that gap in the memo." >>"$memo"
fi
echo "Wrote $memo"
exit 0
