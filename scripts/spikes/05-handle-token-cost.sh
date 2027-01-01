#!/usr/bin/env bash
# Spike 5. Computes the D42 formula. Does not download a tokenizer.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p local/results
MODE="${1:---preflight}"
cargo run -q -p pkm-harness -- spec-examples | tee local/results/spike-05-examples.txt
{
  echo "spike: 05"
  echo "examples: local/results/spike-05-examples.txt"
  echo "note: the examples use the spec estimate handle sizes. They are not tokenizer measurements."
  echo "note: there is no numeric pass line. D48 does not define a token cutoff for a win."
} >local/results/spike-05.txt
if [[ "$MODE" != "--counts" ]]; then
  echo "status: MATH_ONLY" >>local/results/spike-05.txt
  echo "note: write local/results/spike-05-counts.txt and run this script with --counts." >>local/results/spike-05.txt
  echo "Wrote local/results/spike-05.txt"
  exit 0
fi
counts=local/results/spike-05-counts.txt
if [[ ! -f "$counts" ]]; then
  echo "status: BLOCKED" >>local/results/spike-05.txt
  echo "note: missing $counts" >>local/results/spike-05.txt
  exit 2
fi
for key in base32 base58btc hex learned_1 learned_2; do
  value="$(awk -F= -v k="$key" '$1==k {print $2; exit}' "$counts")"
  if [[ ! "$value" =~ ^[0-9]+$ ]]; then
    echo "status: BLOCKED" >>local/results/spike-05.txt
    echo "note: $key must be a non-negative integer" >>local/results/spike-05.txt
    exit 2
  fi
  ratio="$(cargo run -q -p pkm-harness -- ratio --original 1024 --codes 16 --handles "$value" --delimiters 4 --exact 0)"
  echo "leaf_${key}: handles=${value} ratio=${ratio}" >>local/results/spike-05.txt
done
echo "status: COUNTS_RECORDED" >>local/results/spike-05.txt
echo "note: COUNTS_RECORDED is not a winner. You choose the encoding in the results memo." >>local/results/spike-05.txt
echo "Wrote local/results/spike-05.txt"
exit 0
