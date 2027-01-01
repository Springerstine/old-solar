#!/usr/bin/env bash
# Spike 2. Local GGUF only. No download. Synthetic prompt only.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p local/results
OUT=local/results/spike-02.txt
PROMPT="$ROOT/scripts/spikes/prompts/synthetic-summary.txt"
MODE=preflight
if [[ "${1:-}" == "--run" ]]; then
  MODE=run
fi
{
  echo "spike: 02"
  echo "prompt: scripts/spikes/prompts/synthetic-summary.txt"
  echo "note: confirm greedy decoding in your llama.cpp commit. Temperature 0 is not documented as greedy in the CLI README read on 25 Nov 2026."
} >"$OUT"
if [[ "$MODE" == "preflight" ]]; then
  echo "status: PREFLIGHT" >>"$OUT"
  echo "LLAMA_CLI: ${LLAMA_CLI:-unset}" >>"$OUT"
  echo "MODEL_PATH: ${MODEL_PATH:-unset}" >>"$OUT"
  echo "Wrote $OUT"
  exit 0
fi
if [[ -z "${LLAMA_CLI:-}" || -z "${MODEL_PATH:-}" ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: set LLAMA_CLI and MODEL_PATH. The script does not download a model." >>"$OUT"
  exit 2
fi
run_once() {
  local dest="$1"
  if command -v timeout >/dev/null 2>&1; then
    timeout 180 "$LLAMA_CLI" -m "$MODEL_PATH" --temp 0 --top-k 1 --top-p 1 --min-p 0 --seed 1 -n 64 --single-turn --simple-io --no-display-prompt --log-disable -f "$PROMPT" >"$dest"
  else
    "$LLAMA_CLI" -m "$MODEL_PATH" --temp 0 --top-k 1 --top-p 1 --min-p 0 --seed 1 -n 64 --single-turn --simple-io --no-display-prompt --log-disable -f "$PROMPT" >"$dest"
  fi
}
set +e
run_once local/results/spike-02-a.txt
status_a=$?
run_once local/results/spike-02-b.txt
status_b=$?
set -e
echo "run_a_exit: $status_a" >>"$OUT"
echo "run_b_exit: $status_b" >>"$OUT"
if [[ "$status_a" -eq 124 || "$status_b" -eq 124 ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: stopped after 180 seconds. A hang is not a drift fail." >>"$OUT"
  exit 2
fi
if [[ "$status_a" -ne 0 || "$status_b" -ne 0 ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: the CLI exited with an error. This is not a drift fail." >>"$OUT"
  exit 2
fi
if [[ ! -s local/results/spike-02-a.txt || ! -s local/results/spike-02-b.txt ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: stdout is empty. PASS requires two non-empty streams that match." >>"$OUT"
  exit 2
fi
if cmp -s local/results/spike-02-a.txt local/results/spike-02-b.txt; then
  echo "status: PASS" >>"$OUT"
  echo "note: the two stdout streams match. Confirm they are the summary text, not a banner." >>"$OUT"
else
  echo "status: FAIL" >>"$OUT"
  echo "note: stdout bytes differ. Inspect both files before you call this model drift." >>"$OUT"
fi
echo "Wrote $OUT"
exit 0
