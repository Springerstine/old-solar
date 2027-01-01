#!/usr/bin/env bash
# D51 WSL checks. Default is preflight. --smoke and --pinned are opt-in.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p local/results
OUT=local/results/spike-03-wsl.txt
MODE="${1:---preflight}"
{
  echo "spike: 03-wsl"
  echo "mode: $MODE"
  if command -v docker >/dev/null 2>&1; then
    echo "docker: $(docker --version)"
  else
    echo "docker: not found"
  fi
  if command -v nvcc >/dev/null 2>&1; then
    echo "nvcc: $(command -v nvcc)"
  else
    echo "nvcc: not found"
  fi
  if command -v nvidia-smi >/dev/null 2>&1; then
    echo -n "gpu: "
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
  else
    echo "gpu: nvidia-smi not found"
  fi
} >"$OUT"

case "$MODE" in
  --preflight)
    {
      echo "status: PREFLIGHT"
      echo "note: --smoke runs docker run --gpus all with the pinned nbody image digest."
      echo "note: --pinned compiles scripts/spikes/probes/pinned-host-alloc.cu and walks a size ladder."
      echo "note: the ladder is not a pass line. The WSL guide does not publish a byte cap."
      echo "note: keyring is fallback only, and only after native Windows CUDA fails. This script does not call keyring."
    } >>"$OUT"
    echo "Wrote $OUT"
    ;;
  --smoke)
    if ! command -v docker >/dev/null 2>&1; then
      echo "status: BLOCKED" >>"$OUT"
      echo "note: docker is not on PATH." >>"$OUT"
      exit 2
    fi
    # Manifest list for tag nbody, looked up from nvcr.io on 25 Nov 2026.
    # Digest: sha256:59261e419d6d48a772aad5bb213f9f1588fcdb042b115ceb7166c89a51f03363
    image="nvcr.io/nvidia/k8s/cuda-sample@sha256:59261e419d6d48a772aad5bb213f9f1588fcdb042b115ceb7166c89a51f03363"
    set +e
    docker run --gpus all --rm "$image" nbody -gpu -benchmark >local/results/spike-03-wsl-smoke.txt 2>&1
    smoke_status=$?
    set -e
    echo "smoke_exit: $smoke_status" >>"$OUT"
    echo "smoke_log: local/results/spike-03-wsl-smoke.txt" >>"$OUT"
    if [[ "$smoke_status" -eq 0 ]]; then
      echo "status: PASS" >>"$OUT"
      echo "note: the container smoke succeeded. Pinned memory is a separate measurement." >>"$OUT"
    else
      echo "status: FAIL" >>"$OUT"
      echo "note: docker run --gpus all failed." >>"$OUT"
    fi
    echo "Wrote $OUT"
    exit "$smoke_status"
    ;;
  --pinned)
    if ! command -v nvcc >/dev/null 2>&1; then
      echo "status: BLOCKED" >>"$OUT"
      echo "note: nvcc is not on PATH." >>"$OUT"
      exit 2
    fi
    nvcc -o local/results/pinned-host-alloc scripts/spikes/probes/pinned-host-alloc.cu
    best=0
    {
      echo "ladder_mib: 64 128 256 512 1024 2048 4096 8192"
    } >>"$OUT"
    for mb in 64 128 256 512 1024 2048 4096 8192; do
      set +e
      line="$(local/results/pinned-host-alloc "$mb")"
      one=$?
      set -e
      echo "try_${mb}: ${line} exit=${one}" >>"$OUT"
      if [[ "$one" -eq 0 ]]; then
        best="$mb"
      else
        break
      fi
    done
    echo "largest_ok_mib: $best" >>"$OUT"
    echo "status: MEASURED" >>"$OUT"
    echo "note: MEASURED is not PASS. There is no numeric pinned-memory gate." >>"$OUT"
    echo "Wrote $OUT"
    ;;
  *)
    echo "unknown argument: $MODE" >&2
    exit 2
    ;;
esac
