#!/usr/bin/env bash
# Spike 4 header check. Does not clone llama.cpp. Does not load a model.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"
mkdir -p local/results
OUT=local/results/spike-04.txt
{
  echo "spike: 04"
  echo "note: API_PRESENT is not the spike pass. A pass is one synthetic embedding row accepted by a forward call."
  echo "note: use llama_batch_ext_add_embd for a host float row."
  echo "note: llama_batch_ext_add_embd_row reads another context device buffer. It is not the general soft-row path."
} >"$OUT"
if [[ -z "${LLAMA_SRC:-}" ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: set LLAMA_SRC to a local llama.cpp checkout. This script does not clone." >>"$OUT"
  echo "Wrote $OUT"
  exit 2
fi
header="$LLAMA_SRC/include/llama.h"
if [[ ! -f "$header" ]]; then
  echo "status: BLOCKED" >>"$OUT"
  echo "note: include/llama.h is missing under LLAMA_SRC." >>"$OUT"
  exit 2
fi
sha="$(git -C "$LLAMA_SRC" rev-parse HEAD)"
echo "llama_src_sha: $sha" >>"$OUT"
if grep -E -q 'llama_batch_ext_add_embd([^_[:alnum:]]|$)' "$header"; then
  echo "symbol_llama_batch_ext_add_embd: present" >>"$OUT"
  echo "status: API_PRESENT" >>"$OUT"
else
  echo "symbol_llama_batch_ext_add_embd: absent" >>"$OUT"
  echo "status: FAIL" >>"$OUT"
  echo "note: this checkout has no llama_batch_ext_add_embd. Record this fail. Do not invent a replacement." >>"$OUT"
fi
if grep -q "llama_batch_ext_add_embd_row" "$header"; then
  echo "symbol_llama_batch_ext_add_embd_row: present" >>"$OUT"
else
  echo "symbol_llama_batch_ext_add_embd_row: absent" >>"$OUT"
fi
echo "Wrote $OUT"
exit 0
