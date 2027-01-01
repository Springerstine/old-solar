# Spike scripts

The steps and the gates are in `docs/P0-plan.md`.
These scripts do not download a model.
They do not ask for a password.
They write under `local/results/`. That directory is gitignored.

Run preflight first. Preflight does not use the GPU.

| Spike | Windows | Linux, WSL, or Mac |
| --- | --- | --- |
| 1 | `powershell -File scripts/spikes/01-lora-q8-cpu-offload.ps1 -Preflight` | `bash scripts/spikes/01-lora-q8-cpu-offload.sh --preflight` |
| 2 | `powershell -File scripts/spikes/02-summary-determinism.ps1 -Preflight` | `bash scripts/spikes/02-summary-determinism.sh --preflight` |
| 3 native | `powershell -File scripts/spikes/03-d51-native-cuda.ps1 -Preflight` | Native Windows only |
| 3 WSL | Use the bash script inside WSL | `bash scripts/spikes/03-d51-wsl-cuda.sh --preflight` |
| 4 | `powershell -File scripts/spikes/04-soft-row-llamacpp.ps1 -Preflight` | `bash scripts/spikes/04-soft-row-llamacpp.sh --preflight` |
| 5 | `powershell -File scripts/spikes/05-handle-token-cost.ps1 -Preflight` | `bash scripts/spikes/05-handle-token-cost.sh --preflight` |
| 6 | `powershell -File scripts/spikes/06-crypto-shred.ps1` | `bash scripts/spikes/06-crypto-shred.sh` |
| 7 | `powershell -File scripts/spikes/07-pii-bakeoff.ps1` | `bash scripts/spikes/07-pii-bakeoff.sh` |
| 8 | `powershell -File scripts/spikes/08-gate-review.ps1` | `bash scripts/spikes/08-gate-review.sh` |

Opt-in commands that compile or start a container are in `docs/P0-plan.md`.
Do not run those commands as part of the CPU tests.
