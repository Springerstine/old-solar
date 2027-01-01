#!/usr/bin/env bash
# Spike 1 on Linux or WSL. No model download. No secrets. Synthetic data only.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p local/results
OUT=local/results/spike-01.txt
MODE=preflight
COMMAND=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --preflight) MODE=preflight; shift ;;
    --command)
      MODE=command
      COMMAND="${2:-}"
      shift 2
      ;;
    *)
      echo "unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

{
  echo "spike: 01"
  echo "host: $(uname -srm)"
  if [[ -r /proc/meminfo ]]; then
    awk '/^MemTotal:/ {print "mem_total_kb:", $2}' /proc/meminfo
  else
    echo "mem_total_kb: unavailable"
  fi
  if command -v nvidia-smi >/dev/null 2>&1; then
    echo -n "gpu: "
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
  else
    echo "gpu: nvidia-smi not found"
  fi
} >"$OUT"

if [[ "$MODE" == "preflight" ]]; then
  {
    echo "status: PREFLIGHT"
    echo "note: the LoRA program is not in week 0. Pass --command when it exists."
    echo "note: there is no numeric pass line. Record tokens per second, peak host RAM, checkpoint bytes, and replay seconds."
  } >>"$OUT"
  echo "Wrote $OUT"
  exit 0
fi

if [[ -z "$COMMAND" ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: --command needs a program string" >>"$OUT"
  exit 2
fi

echo "command: $COMMAND" >>"$OUT"
sample=local/results/spike-01-mem-samples.txt
: >"$sample"
sampler_pid=""
if [[ -r /proc/meminfo ]]; then
  (
    while true; do
      awk '/^MemAvailable:/ {print $2}' /proc/meminfo
      sleep 0.2
    done
  ) &
  sampler_pid=$!
fi

set +e
if [[ -x /usr/bin/time ]]; then
  /usr/bin/time -v -o local/results/spike-01-time.txt bash -c "$COMMAND"
  cmd_status=$?
else
  bash -c "$COMMAND"
  cmd_status=$?
fi
set -e
if [[ -n "$sampler_pid" ]]; then
  kill "$sampler_pid" 2>/dev/null || true
  wait "$sampler_pid" 2>/dev/null || true
fi

{
  echo "status: MEASURED"
  echo "command_exit: $cmd_status"
  if [[ -s "$sample" ]]; then
    min_avail="$(sort -n "$sample" | head -n 1)"
    total="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
    echo "min_mem_available_kb: $min_avail"
    echo "total_minus_min_available_kb: $((total - min_avail))"
  fi
  if [[ -f local/results/spike-01-time.txt ]]; then
    echo "time_log: local/results/spike-01-time.txt"
    echo "note: Maximum resident set size in that log is the child peak RSS from /usr/bin/time -v."
  fi
  echo "note: MEASURED is not PASS. You set PASS or FAIL after the four records exist."
} >>"$OUT"
echo "Wrote $OUT"
exit 0
