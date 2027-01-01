# P0 plan

This plan covers the spikes after week 0.
Week 0 is the skeleton in this repository.
Week 0 does not run the spikes.
Week 0 does not build the training loop, the store, or the PII models.

The decision source for D1 through D51 is Design Spec v0.6.
D52, D53, and D54 were decided on 25 Nov 2026. The note calls that revision v0.8 and v0.8.1.
This plan does not copy the spec.
Spec: Design Spec v0.6

Durations in the spec are estimates.
Figures marked `computed` or `estimate` keep that label.

## Hardware you have

You have a Windows PC with an RTX 4080 Super and 64 GB of RAM.
You have an M1 MacBook Pro with 32 GB of RAM.
You reported these machines.
Design Spec v0.6 records the same RAM sizes (D26).
Local test isolation is not set up.

The spec estimates the Q8_0 base at about 8.7 GB (estimate, D26, D34).
You still log the real peak host RAM.
The 8.7 GB figure is an estimate in the spec.

## Order

Use this order. It is your order.
Design Spec v0.6 groups the same work in a different order.

| Your step | Work | Spec name | Spec week (estimate) |
| --- | --- | --- | --- |
| 1 | LoRA on Q8_0 with CPU offload | Spec spike 1 | Week 1, after the D51 check |
| 2 | Summary determinism | Spec spike 4 | Week 1 |
| 3 | D51 Windows CUDA check | The spec puts this first | Week 1, before spike 1 |
| 4 | Soft-row input to llama.cpp | Spec spike 2 | Week 2 |
| 5 | Handle token cost | Spec spike 3 | Week 2 |
| 6 | Crypto-shred prototype | Spec spike 5 | Weeks 2-3 |
| 7 | PII bake-off and the D47 read | Spec spike 6, plus D47 | Weeks 2-4 |
| 8 | Gate review and the results memo | P0 gate review | Weeks 4-5 |

The spec runs the D51 check before the LoRA spike.
Your order runs D51 third.
Do not treat a native-Windows build failure as a LoRA failure.
If step 3 fails, run step 1 again in the WSL2 fallback.

## What "pass" means in P0

Spec section 8 gives the P0 line: "Harness repeats within 1 point; each spike passes or returns a documented fail."

The spec does not name the metric for "1 point."
The approved reading is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.
Write the measured result in `docs/P0-results.md`.

A documented fail is a real P0 outcome.
Write the error. Name the decision id. Stop that path.

These later gates do have numeric lines. They are not P0 spike gates:

- P1: time to first token drops by 2x or more on reused items (spec sections 8 and 12).
- P2: 90% or more of full-context accuracy at 64x effective ratio per prompt (spec section 8, D22, D42).
- P3: invented-handle rate under 1%. The wrong-but-valid rate under 1% is marked proposed (spec section 8, D48).

## Spike 1. LoRA on Q8_0 with CPU offload

Decisions: D1, D2, D34, D37, D40.

Gate: one LoRA training step runs on Qwen3-8B-Base at Q8_0, with CPU offload from host RAM.
You record four measurements: tokens per second, peak host RAM, checkpoint size in bytes, and replay time in seconds.
The spec asks for those four records (section 12).
The spec does not set a minimum speed, a maximum RAM, a maximum checkpoint size, or a maximum replay time.
There is no numeric pass line in the spec.
Approved lines are in the approved numeric gates section.
The owner approved them on 25 Nov 2026.
The peak host RAM line is under 56 GiB.

Hardware: the Windows PC, RTX 4080 Super, 64 GB RAM.
The M1 is not the training machine (F18).
Run native Windows if spike 3 passes.
If spike 3 fails, run this spike in the WSL2 fallback and say so in the result file.

Model: Qwen3-8B-Base. The model card is https://huggingface.co/Qwen/Qwen3-8B-Base
The config read on 25 Nov 2026 has 36 layers, 8 key-value heads, head size 128, and vocab size 151936.
Source: https://huggingface.co/Qwen/Qwen3-8B-Base/raw/main/config.json
That URL is the current `main` file. It is not a pinned commit.
Use a Q8_0 file of that base. Record the file hash and the URL you used.
Do not commit the file.

Stack: candle-core 0.11.1 with the `cuda` feature.
Source: https://crates.io/crates/candle-core/0.11.1
The training loop is not in this revision. D2 says you write it. That work is the spike.

Steps:

1. On the Windows PC, open PowerShell in this repository.
2. Run `powershell -File scripts/spikes/01-lora-q8-cpu-offload.ps1 -Preflight`
3. Read `local/results/spike-01.txt`. Confirm the GPU name and the total physical RAM.
4. The script does not download a model.
5. When your LoRA program exists, run `powershell -File scripts/spikes/01-lora-q8-cpu-offload.ps1 -Command "<your program>"`
6. The script runs the command you pass. Use synthetic data only.
7. Record the four measurements in `local/results/spike-01.txt`.
8. Set the status line to `PASS` or `FAIL`.
9. The script overwrites that file. Copy a finished record before you run the script again.

The script logs two RAM numbers. One is the child process peak working set. One is the lowest free physical memory seen during the run, subtracted from total physical memory. Other programs affect the second number. Label both in the file. The spec says "log peak host RAM." It does not name the Windows counter.

If the step does not run, set status `FAIL` and paste the error.
Spec section 13 lists fallbacks to bring back: train on Q5_K_M or Q4_K_M, lower the rank, shorten sequences, or cut variants (D9, D10).
The spec does not define "too slow" as a number.

On the WSL fallback, use `bash scripts/spikes/01-lora-q8-cpu-offload.sh --preflight` and `--command` the same way.
When `/usr/bin/time` exists, that script also stores `local/results/spike-01-time.txt`.
Maximum resident set size in that log is the child peak RSS.

## Spike 2. Summary determinism

Decision: D30.

Gate: the same summary run twice on the pinned node does not drift.
The spec says the test fails on drift.
The spec does not give a numeric tolerance.
The approved line is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.
The spec also says bit-exact greedy summaries are not yet proven ("What this spec could not verify").
Record whether you compared bytes or tokens.
There is no numeric pass line.

Hardware: the 4080 PC. That PC is the pinned node (D27, D30).
Do not compare a Mac run with a PC run for this gate.

The llama.cpp CLI README documents `--temp`, `--top-k`, `--top-p`, `--min-p`, `--seed`, `-n` / `--predict`, `--single-turn`, `--simple-io`, `--no-display-prompt`, `--log-disable`, and `-f`.
Source, master page, read 25 Nov 2026: https://github.com/ggml-org/llama.cpp/blob/master/tools/cli/README.md
That README does not say that temperature 0 is greedy.
You must confirm greedy decoding in the commit you build.
D30 requires pinned greedy decoding.

On 25 Nov 2026 the GitHub API reported this master tip for ggml-org/llama.cpp: `0cac1220e35a25fcfbe58e115ee2282a2de76142`.
Source: https://github.com/ggml-org/llama.cpp/commit/0cac1220e35a25fcfbe58e115ee2282a2de76142
Master moves. Record the commit you build.

Steps:

1. Put a local GGUF path in `MODEL_PATH`. Use a Q8_0 file of Qwen3-8B-Base. Do not commit it.
2. Put the `llama-cli` path in `LLAMA_CLI`.
3. Run `powershell -File scripts/spikes/02-summary-determinism.ps1 -Preflight` on Windows, or `bash scripts/spikes/02-summary-determinism.sh --preflight` in WSL.
4. Preflight does not load the model.
5. Run the same script with `-Run` or `--run`.
6. The script runs the CLI twice on `scripts/spikes/prompts/synthetic-summary.txt`.
7. The script compares stdout bytes.
8. If the process waits, the script stops it after 180 seconds and sets status `BLOCKED`. A hang is not a drift fail.
9. If stdout differs, open both files. A banner in both files is not model drift. Record what you compared.
10. Set status `PASS` only when the two summary texts match. Set `FAIL` when they drift.

The script uses `-m` and a local file. It has no model-download flag.

## Spike 3. D51 native Windows CUDA, then the WSL fallback checks

Decision: D51.

Gate: candle CUDA builds on native Windows, and a probe opens CUDA device 0.
If that build fails, the fallback is a separate WSL2 distro. You still run the WSL checks below.
The spec does not set a pinned-memory size, a bandwidth floor, or a build-time limit.
There is no numeric pass line in the spec.
The approved line is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.

Hardware: the Windows PC.

### 3a. Native Windows

candle-core 0.11.1 exposes `Device::new_cuda`.
The 0.11.1 source page read on 25 Nov 2026 shows `pub fn new_cuda(ordinal: usize)`.
Source: https://docs.rs/crate/candle-core/latest/source/src/device.rs
The crate page for 0.11.1 lists the `cuda` feature.
Source: https://crates.io/crates/candle-core/0.11.1

The candle install guide tells you to run `nvcc --version` and `nvidia-smi --query-gpu=compute_cap --format=csv`.
It tells you to set `CUDA_COMPUTE_CAP`.
Source: https://huggingface.github.io/candle/guide/installation.html
A public build log shows the value `89` with no dot.
Source: https://github.com/huggingface/candle/issues/2241
The install guide's example `nvidia-smi` line shows a dotted value such as `8.9`.
The script removes the dot (`8.9` becomes `89`) and records both strings.
If the build rejects the value, run again with the dotted string. Record which string built.

A public candle issue says Windows CUDA builds need the x64 Native Tools Command Prompt so `cl.exe` is on `PATH`.
Source: https://github.com/huggingface/candle/issues/2241
That is a user report. It is not a result from your PC.

Steps:

1. Open the x64 Native Tools prompt, or a prompt where `cl.exe` and `nvcc` are on `PATH`.
2. Run `powershell -File scripts/spikes/03-d51-native-cuda.ps1 -Preflight`
3. Read `local/results/spike-03-native.txt`.
4. When you are ready to compile, run `powershell -File scripts/spikes/03-d51-native-cuda.ps1 -RunBuild`
5. `-RunBuild` downloads crate sources from crates.io. It does not download a model. It does not train.
6. A successful device open is status `PASS` for the native build.
7. A compile error or a device error is status `FAIL` for native Windows. Then use the WSL2 fallback for training. The D51 decision already names that fallback.

### 3b. WSL2 CUDA container

The CUDA on WSL user guide says the NVIDIA Container Toolkit for Docker supports `--gpus all` only.
The same guide says pinned system memory is limited. It does not publish a byte cap.
Source: https://docs.nvidia.com/cuda/wsl-user-guide/
The guide's container example is `docker run --gpus all nvcr.io/nvidia/k8s/cuda-sample:nbody nbody -gpu -benchmark`.
The script does not use that floating tag.
It pins the manifest-list digest for tag `nbody` looked up from nvcr.io on 25 Nov 2026.

Microsoft documents `.wslconfig` key `memory` with default "50% of total memory on Windows."
The file applies to all WSL2 distributions.
Source: https://learn.microsoft.com/en-us/windows/wsl/wsl-config
One memory value is shared. A CI distro and a training distro compete for it (D51).

Steps:

1. In WSL, run `bash scripts/spikes/03-d51-wsl-cuda.sh --preflight`
2. Preflight does not pull an image and does not start a container.
3. To run the guide's smoke command, run `bash scripts/spikes/03-d51-wsl-cuda.sh --smoke`
4. `--smoke` pulls the pinned image if it is not local. That pull is a container image, not a model weight. Run it only when you accept the download.
5. To measure pinned memory, run `bash scripts/spikes/03-d51-wsl-cuda.sh --pinned`
6. The probe calls `cudaHostAlloc` with `cudaHostAllocDefault`.
   Source: https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__MEMORY.html
7. The probe tries 64, 128, 256, 512, 1024, 2048, 4096, and 8192 MiB.
   These sizes are a ladder. They are not a pass line.
8. Record the largest size that prints `ok`. Run the same ladder on native Windows if `nvcc` is available: `bash scripts/spikes/03-d51-wsl-cuda.sh --pinned` from a shell that has `nvcc`, or compile `scripts/spikes/probes/pinned-host-alloc.cu` by hand.
9. Set status in `local/results/spike-03-wsl.txt` to `PASS` or `FAIL` for the container smoke. Record the pinned-memory ladder as a measurement.

### 3c. Keyring, fallback only

Run this only if native Windows candle CUDA fails.
The spec says the fallback must check keyring inside WSL2 (D51, D36).
Design Spec v0.6 names keyring 4.2.0.
Confirm that version in the crate docs before you call it: https://crates.io/crates/keyring
This repository does not ship a keyring program.

Steps:

1. Read the keyring 4.2.0 API.
2. Set, read, and delete one synthetic value. Use service name `old-solar-d51-synthetic` and user name `synthetic`.
3. Delete the entry before you finish.
4. Do not store a real key. Do not store a password you use elsewhere.
5. Write the result in `local/results/spike-03-wsl.txt`.

## Spike 4. Soft-row input to llama.cpp

The spec section 12 calls this spike 2.
There is no numeric pass line in the spec.
A pass in the spec is a forward call that accepts one synthetic embedding row and returns success.
The approved line is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.
A fail is a written note that the commit you built cannot take that input.

Hardware: the M1 is the llama.cpp serving machine (F18). Run the check there.
Also run it on the 4080 PC if that PC will serve the same file.
Record the machine name in the result file.
Use a local GGUF. Do not commit it. Use synthetic float rows. Do not use personal text.

On 25 Nov 2026, master `include/llama.h` showed these facts.
Source page: https://github.com/ggml-org/llama.cpp/blob/master/include/llama.h
The master tip that day was `0cac1220e35a25fcfbe58e115ee2282a2de76142`.
Read the header in your own checkout. Master moves.

- `llama_batch` has `float * embd`. The header marks `llama_batch` deprecated in favor of `llama_batch_ext`.
- `llama_batch_ext_add_embd` adds an input embedding (`struct llama_embd` with `data`, `n_rows`, and `n_embd`).
- `llama_decode` is marked deprecated in favor of `llama_process`.
- `llama_model_load_from_file` and `llama_init_from_model` load a model and make a context.
- `llama_batch_ext_add_embd_row` is a different call. Its comment says the row comes from another context's layer-input device buffer. `llama_supports_embd_row` says that path needs a DFlash or DSpark decoder context.
- Use `llama_batch_ext_add_embd` for a host float row. Do not treat `add_embd_row` as the general soft-row path.

Steps:

1. Set `LLAMA_SRC` to a local llama.cpp checkout. The script does not clone.
2. On the Mac or in WSL, run `bash scripts/spikes/04-soft-row-llamacpp.sh --preflight`
3. On Windows PowerShell, run `powershell -File scripts/spikes/04-soft-row-llamacpp.ps1 -Preflight`
4. The script records `git rev-parse HEAD` and searches `include/llama.h`.
5. Status `API_PRESENT` means the header contains `llama_batch_ext_add_embd`. That status is not the spike pass.
6. Status `FAIL` means that symbol is absent. Write that result. Do not invent a replacement API.
7. You still write the forward call in the spike. Keep it out of the CPU tests. Use one synthetic row. Record the return code of `llama_process` (or of the decode call your commit still has).

## Spike 5. Handle token cost, including learned handles

Decisions: D4, D42, D48. Also D33 and D22 for the later 64x gate.

D4 tells you to measure Qwen3 tokens per handle for base32, base58btc, and hex.
D48 says you switch to short learned handle tokens if they win the D4 spike.
The spec does not define "win" as a token cutoff.
The 64x line is the P2 gate, not a P0 pass line.
The spec's code-ratio figures, about 69-72x and about 65-66x, are computed planning figures (D42). They are not pass lines for this spike.
There is no numeric pass line for spike 5 in the spec.
The approved line is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.

Hardware: either machine. This count is a CPU tokenizer job.
You need the Qwen3-8B-Base tokenizer locally.
The script does not download it.
Do not commit tokenizer files or model weights.

The formula (D42) is:

`effective ratio = original tokens / (code tokens + handle tokens + delimiter tokens + exact text expanded)`

`pkm-harness` computes that formula.
The unit tests lock the spec's worked arithmetic. Handle sizes of 15-25 and 1-2 tokens are estimates in the spec. The fractions are computed.

Steps:

1. Run `bash scripts/spikes/05-handle-token-cost.sh --preflight` or `powershell -File scripts/spikes/05-handle-token-cost.ps1 -Preflight`
2. Read `local/results/spike-05-examples.txt`. This file is the formula output. It is not a tokenizer measurement.
3. Tokenize your candidate handle strings with the local Qwen3 tokenizer. Record the commit or file hash of the tokenizer.
4. Write `local/results/spike-05-counts.txt` with these integer lines:

```text
base32=0
base58btc=0
hex=0
learned_1=0
learned_2=0
```

Replace the zeros with your counts.
5. Run the script with `--counts` or `-Counts`.
6. The script writes ratios. It does not declare a winner.
7. You choose base32, base58btc, hex, or learned handles in the results memo. Cite the counts. If you pick learned handles, say that this revises F8 (D48).

## Spike 6. Crypto-shred prototype with D44 staging

Decisions: D20, D32, D40, D41, D44.

The prototype is not in this revision.
There is no numeric pass line in the spec.
The spec's latency words are estimates: write ack in milliseconds (estimate), and release in seconds to minutes (estimate).
Do not use those estimates as pass lines.
The approved lines are in the approved numeric gates section.
The owner approved them on 25 Nov 2026.

Hardware: the logic tests can run on either machine, on synthetic data.
Replay time uses the 4080 PC and the checkpoints from spike 1 (D40).

A later build passes this spike when all of these are true on synthetic data:

1. A write returns a ticket id. The ticket is not a handle. The resolver cannot cite it (D44).
2. A rule can flag a synthetic marker you choose, such as the token `PII_MARK`.
3. Release writes an HMAC-SHA256 name when any check flagged the item (D32).
4. Release writes a sha2-256 name when no check flagged the item (D3, D44).
5. The HMAC multihash uses the private-use code `0x300001` (D41, proposed value).
6. Forget destroys the item key. After forget, the bytes are not readable (D20).
7. Forget before release does not append the item to the log (D44).
8. Checkpoint rewind loads the last adapter checkpoint from before the item's first use, then replays without that item (D40). Record the replay time. There is no maximum.

Steps:

1. Run `bash scripts/spikes/06-crypto-shred.sh` or `powershell -File scripts/spikes/06-crypto-shred.ps1`
2. The script writes `local/results/spike-06.txt` with status `NOT_RUN` and this checklist.
3. When the prototype exists, run it on synthetic data only. Change the status to `PASS` or `FAIL`.
4. Do not put a real key, a real store, or personal text in the result file.

## Spike 7. PII bake-off and the D47 license read

Decisions: D35, D43, D45, D46, D47.

Gate for D43: keep the candidate with higher recall on your own labeled data.
Loose span edges are acceptable.
The spec does not set a minimum recall.
There is no numeric pass line in the spec.
The approved floor is 0.95.
It is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.
Keep the higher recall when both models pass that floor.

Candidates:

- Laya Experts pii: https://huggingface.co/goku-san/laya-experts
- knowledgator/gliner-pii-base-v1.0: https://huggingface.co/knowledgator/gliner-pii-base-v1.0

Non-English text goes to the GLiNER model (D45).
If Laya wins English and you still need non-English coverage, both models ship (D45).

The model-card scores are not your scores.
The spec says the Laya figures are self-reported on synthetic English documents.
Do not copy those figures into the result as if you measured them.

Hardware: either machine for a CPU ONNX run. The PC has more RAM if an export needs it.
Do not download weights as part of the CPU tests.
Do not commit weights, ONNX files, or labels.

### D47 license read

Do this before you adopt Laya. The bake-off may run while you read.

1. Read the dataset card and README for https://huggingface.co/datasets/ai4privacy/pii-masking-openpii-1.5m
2. The spec records an early finding from 24 Nov 2026: the README states CC-BY-4.0 and asks for credit to "Ai4Privacy / Ai Suisse SA." The Hugging Face tag is `other` with license name cc-by-4.0.
3. That early finding is not the adoption decision. You read the full terms.
4. If you adopt Laya, record the attribution in a NOTICE file in a later change.
5. Do not use https://huggingface.co/datasets/ai4privacy/pii-masking-400k
   The spec says its README limits commercial use without a license.
6. Write the license result in `local/results/spike-07.txt`. Status `PASS` means the terms are compatible and the attribution is recorded. Status `FAIL` means you will not adopt Laya. The GLiNER bake-off can still finish.

### Labels

D46 is your time, not a code spike. See the OK list below.
Real items stay on your machine.
Do not commit them. Do not put them in CI (D39, D46).
The script writes a synthetic fixture under `local/results/`. That fixture cannot decide recall.

Steps:

1. Run `bash scripts/spikes/07-pii-bakeoff.sh` or `powershell -File scripts/spikes/07-pii-bakeoff.ps1`
2. Read the checklist in `local/results/spike-07.txt`. Status stays `NOT_RUN` until you finish the bake-off and the license read.
3. Score recall on the labeled set you keep off git. Record English and non-English separately (D43, D45).
4. Set the bake-off status to `PASS` when you name the winner, or `FAIL` when you document that neither run completed.

D53 is decided. Local Qwen3-8B gives the second labels. Agreement is a sanity check only.
D52 is decided. Use Label Studio in a throwaway local container. Give it no network. Delete the container and its volume after export.
D46 also names span F1 for label agreement (Hripcsak and Rothschild, 2005, as cited by the spec).
The spec does not set a minimum agreement score.
There is no numeric fail line for agreement.
The approved record rule is in the approved numeric gates section.
The owner approved it on 25 Nov 2026.

## Spike 8. Gate review and the results memo

Decisions: D28, and the P0 line in spec sections 8 and 12.

Gate: each spike is `PASS` or a documented `FAIL`, and you write go or no-go for P1.
P1 starts after 22 Dec 2026 (D28).
The "1 point" metric is still undefined in the spec.
The approved numeric gates section gives the reading.
The owner approved it on 25 Nov 2026.
The gate script does not apply it.

Steps:

1. Finish spikes 1 through 7. Keep the result files under `local/results/`. Do not commit that directory.
2. Run `bash scripts/spikes/08-gate-review.sh` or `powershell -File scripts/spikes/08-gate-review.ps1`
3. The script writes `local/results/gate-memo.md`.
4. The script does not choose go or no-go.
5. You add `docs/P0-results.md` in a later change. The memo must say go or no-go for P1.
6. A go means you accept the records, including documented fails. A no-go means you stop before P1.
7. Include the D54 tests below. They are part of P0. They are not week 0.

## D54 tests. Later spikes

Decision: D54. Decided 25 Nov 2026.
These tests are not in this revision.
Do not implement them in week 0.
The decision note places them in weeks 2-3.
The duration is about 3-4 days (estimate).
That duration is the note's estimate. It is not a measurement.

Hardware: the Windows PC and the M1, for the drift test.
The other three tests can run on the pinned 4080 PC.
Use synthetic text, or a corpus you already mark as non-PII.
Do not put personal data in the repo.
Do not build a shared dictionary from personal text.

The spec has no numeric pass line for these four tests.
Approved lines are in the approved numeric gates section.
The owner approved them on 25 Nov 2026.
Index flips are recorded. They are not a P0 fail.

### D54-1. zstd dictionary ratio and speed

Compare zstd with a non-PII dictionary and zstd without a dictionary.
Record the ratio. Ratio means original bytes divided by compressed bytes.
Record compress speed and decompress speed in bytes per second.
The decision note says exact text is about 3-5x (estimate from xz/gzip enwik9 figures).
That band is not a result on your corpus.
Source for the band: the D54 decision note, 25 Nov 2026. It points at enwik9 tables on bellard.org. This plan does not copy those tables.

### D54-2. Integer codebook versus float QA drop

Pick FSQ or residual VQ in the spike. Record which one you pick.
Score QA on the same leaves for integer codes and for float codes.
Record the drop.
The decision note says quantization may lower QA quality. P0 measures that drop.
No drop limit is in the spec.

### D54-3. Fidelity scores and decode-output hashes

On the pinned node, write a fidelity score and a decode-output hash for each code in the test set.
Decode again on that node.
Compare the new decode hash with the stored hash.
Record the score distribution. The spec does not define the score scale.
Do not invent a cutoff before you see the distribution.

### D54-4. H4 M1 versus PC drift

Encode the same leaves on the M1 and on the PC.
Measure float drift.
Measure codebook index flips.
Record the flip count.
Index flips are not a P0 fail.
D54 makes the PC the only encoder.
Float KV codes may differ. D54 keeps them node-pinned.
Integer codes are supposed to be bit-exact once the PC stores them.
This test records the drift. It is not already measured.

Steps:

1. Read `docs/adr/D54-layered-tiers.md` and `docs/learning/d54-layered-tiers.md`.
2. Run the four tests on your machines after spikes 1 through 7 have a place to record results.
3. Write `local/results/spike-d54.txt`.
4. Set status `PASS` or `FAIL` from the approved lines. A codebook index flip does not set `FAIL`.
5. Do not commit model weights, dictionaries built from personal text, or personal data.

## Week-0 items that need your OK

These spec week-0 items are not done. They need your decision. This repository does not do them.

| Item | Spec | What is true now |
| --- | --- | --- |
| Local test machines | D23, D38, section 10 | Tests run on the owner's machines. This repository does not use GitHub CI. Do not change repository settings from this plan. |
| Low-privilege Windows user | D50 | Not created. CPU Windows tests are meant to run as this user. |
| WSL2 GPU container | D39 | Not created. Linux GPU tests are meant to run in this container. |
| No-key M1 user | D39 | Not created. The Mac test user has no real data and no keys. |
| Labeling time | D46 | Not scheduled. The spec estimates 10-14 hours (estimate) for about 200 corrections, a gold subset, and a second pass. |
| Labeling tool | D52 | Decided on 25 Nov 2026. Label Studio in a throwaway local container. No network. Delete it after export. |
| Second labeler | D53 | Decided on 25 Nov 2026. Local Qwen3-8B labels the gold subset. Agreement is a sanity check only. |

D52 and D53 do not need another decision.
Labeling still needs your time (D46).
The spec also estimates about 30 GB of model downloads (estimate) when you set up the machines. That download is yours to start. This repository does not start it. Do not spend money.

## Other P0 work this eight-step list does not cover

Spec section 12 also names these items. They are not separate steps above.

- Isolation test (spec section 10). A local test must fail when it tries to read the keychain, `keys.db`, and the store (D39). This waits until the isolated test users exist.
- Special-token rows (D5). Not in this revision.
- KV-code insert probe. Not in this revision. The spec says the KV insert path is unverified (D9).

## How to run the CPU tests

This repository does not use GitHub CI.
Run the CPU tests on your machine.

- The toolchain is Rust 1.83.0, the compiler used to run these tests in week 0.
- The steps are `cargo fmt --all -- --check`, `cargo clippy --workspace --all-targets -- -D warnings`, and `cargo test --workspace`.
- The tests do not download a model.
- The tests do not read a secret.
- The tests do not build the candle CUDA probe. That package is excluded from the workspace.
- Spec section 10 also names `cargo deny` and `cargo audit`. They are not in the week-0 test commands. The week-0 library has no third-party crate. Add those checks when crates arrive.
- Spec section 10 also names a Linux, Windows, and macOS matrix on your machines. That matrix waits for your OK.

D24 records that this work lives in a public repository.
This plan does not change repository visibility.

## Result files

Scripts write under `local/results/`. That directory is gitignored.

Do not commit result files, model files, tokenizer files, or personal data.
Do not put secrets in the result files.

| File | Spike |
| --- | --- |
| `local/results/spike-01.txt` | 1 |
| `local/results/spike-02.txt` | 2 |
| `local/results/spike-03-native.txt` | 3 native |
| `local/results/spike-03-wsl.txt` | 3 WSL |
| `local/results/spike-04.txt` | 4 |
| `local/results/spike-05-examples.txt` | 5 formula |
| `local/results/spike-05-counts.txt` | 5 your token counts |
| `local/results/spike-05.txt` | 5 summary |
| `local/results/spike-06.txt` | 6 |
| `local/results/spike-07.txt` | 7 |
| `local/results/spike-d54.txt` | D54 tests |
| `local/results/gate-memo.md` | 8 draft |

Commands are listed in `scripts/spikes/README.md`.

## Approved numeric gates

The owner approved these lines on 25 Nov 2026.
Every line in this section is APPROVED.
The owner changed three lines.
The PII recall floor is 0.95.
M1-versus-PC codebook index flips are recorded. They are not a P0 fail. D54 makes the PC the only encoder.
LoRA peak host RAM is under 56 GiB.
The owner approved every other line with the number already written.
This repository has not measured these thresholds.
Where the number is a judgment, the line says estimate and names the basis.

### P0 harness repeat

- Metric: absolute difference between two repeats of the same QA score. Use one score, exact match or F1, for both runs.
- Threshold: at most 1 percentage point. APPROVED.
- How measured: run the same synthetic eval twice on the pinned node. Subtract the scores.
- Source: Design Spec v0.6 section 8 says "within 1 point." The spec does not define the unit. Reading "point" as one percentage point is an estimate of that phrase. It is not a measured result.

### Spike 1. LoRA step

- Metric: peak host RAM during the step.
- Threshold: under 56 GiB. APPROVED.
- How measured: use the RAM lines in `local/results/spike-01.txt`. Name which counter you use.
- Source: the PC has 64 GB of RAM. You reported that figure. D26 records it. The owner set this cap at under 56 GiB on 25 Nov 2026. This is a fit check. It is not a speed target.

- Metric: wall time for one training step.
- Threshold: under 30 minutes. APPROVED. Estimate.
- How measured: time one step on the PC. Log the time.
- Basis: 30 minutes is long enough to see a slow step and short enough to catch a hang in one work block. No paper states this number.

- Metric: adapter checkpoint size.
- Threshold: the file exists and its size is greater than 0 bytes, and you log the size. APPROVED.
- How measured: record the file size in bytes.
- Source: D40 says checkpoint size is measured in P0. The spec sets no maximum. The number 0 means the file is non-empty. It is not a size target.

- Metric: replay time for the synthetic spike run.
- Threshold: under 12 hours. APPROVED. Estimate.
- How measured: time the rewind and replay. Log the seconds.
- Basis: D37 says recent items leave the weights within one night. 12 hours is an estimate of that window. It is not a measured night.

### Spike 2. Summary determinism (D30)

- Metric: differing stdout bytes between two runs on the pinned node.
- Threshold: 0 bytes. APPROVED.
- How measured: the spike 2 script compares the two stdout files. Confirm the bytes are the summary, not a banner.
- Source: D30 says the test fails on drift. The spec gives no tolerance. Zero bytes is the strict reading of "no drift." The spec also says bit-exact greedy summaries are not yet proven. This line does not claim they are proven.

### Spike 3. D51 pinned memory

- Metric: largest successful `cudaHostAlloc` on native Windows.
- Threshold: at least 1024 MiB. APPROVED. Estimate.
- How measured: run the pinned-memory ladder in `scripts/spikes/03-d51-wsl-cuda.sh --pinned` on native Windows, or the same probe by hand. Record `largest_ok_mib`.
- Basis: Design Spec v0.6 section 7 estimates about 3-5 GB streamed per pass (estimate). 1024 MiB is a smoke size below that band. It checks that pinning works. It is not NVIDIA's cap. The CUDA on WSL guide says pinned memory is limited and gives no byte cap. If WSL is below 1024 MiB and native Windows meets it, that result supports the native path. It is not a product fail by itself when native Windows builds.

### Spike 4. Soft-row input

- Metric: return code from `llama_process`, or from the decode call your commit still has, on one synthetic embedding row.
- Threshold: 0. APPROVED.
- How measured: one forward call with synthetic floats. Log the return code and the llama.cpp commit.
- Source: `include/llama.h` on master, read 25 Nov 2026, says return value 0 is success for `llama_decode`. The same page says `llama_process` uses those return values. Master moves. Re-read your commit. https://github.com/ggml-org/llama.cpp/blob/master/include/llama.h

### Spike 5. Handle tokens (D4, D48)

- Metric: measured Qwen3 tokens for one learned handle, and the code-ratio need from `pkm-harness`.
- Threshold: learned handles win only if the measured count is at most 2 tokens and the code-ratio need is lower than the best of base32, base58btc, and hex. APPROVED.
- How measured: tokenize locally. Fill `local/results/spike-05-counts.txt`. Run the spike 5 script. Compare the ratios it prints.
- Source: D48 says the prompt carries 1-2 learned tokens per item (estimate). The comparison uses the D42 formula. The count 2 is the top of that estimate. It is not a tokenizer result from this repository. If your count is above 2, learned handles do not win under this approved line.

### Spike 6. Crypto-shred (D20, D44)

- Metric: readable copies of the forgotten item after forget.
- Threshold: 0 copies. APPROVED.
- How measured: after forget on synthetic data, try to read the blob, the codes, and the staged copy. Count readable copies.
- Source: D20. Real erasure means the bytes are not readable. The number 0 is that meaning. It is not a measured shred test.

- Metric: time from write to ack.
- Threshold: under 1000 ms. APPROVED. Estimate.
- How measured: time a synthetic write on the CPU. Log the milliseconds.
- Basis: the spec says the ack is in milliseconds (estimate). 1000 ms is a one-second cap on that word. It is not a measured ack.

- Metric: time from write to release.
- Threshold: under 600 seconds. APPROVED. Estimate.
- How measured: time a synthetic item from ack to release. Log the seconds.
- Basis: the spec says release takes seconds to minutes (estimate). 600 seconds is a 10-minute cap so a stuck check fails. It is not a measured release.

### Spike 7. PII recall (D43) and license (D47)

- Metric: recall on your corrected set, English and non-English reported apart.
- Threshold: at least 0.95 for the model you ship. APPROVED. Estimate.
- How measured: score recall on the labels that stay off git. The higher recall still wins if both models pass the floor.
- Basis: the spec records Laya's self-reported recall of 0.978 on its own synthetic English documents. That figure is not your result. The owner set the floor at 0.95 on 25 Nov 2026. English and non-English use that same floor.

- Metric: count of license terms that block your local use of Laya.
- Threshold: 0 blocking terms. APPROVED.
- How measured: read the openpii-1.5m terms. Count terms that forbid the intended use. Record the count and the citation.
- Source: D47 says you adopt Laya only if the terms are compatible. The number 0 means "no blocking term." It is not a license score from a scan.

### D46 and D53 agreement

- Metric: span F1 between your labels and the local Qwen3-8B labels on the gold subset.
- Threshold: write the score in the memo. Do not fail P0 on the score. APPROVED.
- How measured: compute span F1. Also report the blind-subset anchoring result apart from this score.
- Source: D53 says the agreement is a sanity check only. Hripcsak and Rothschild, 2005, is the spec's citation for span F1. This plan does not take a cutoff from that paper.
- Warning, not a fail: if span F1 is below 0.5, add one sentence to the memo. APPROVED. Estimate. Basis: 0.5 is a round midpoint chosen so a very low score is visible. It is not a published cutoff.

### D54-1. zstd ratio and speed

- Metric: original bytes divided by compressed bytes, with a non-PII dictionary and without one.
- Threshold: at least 2x on the test corpus for the better of the two setups. APPROVED. Estimate.
- How measured: compress the same synthetic or non-PII corpus both ways. Log both ratios and both speeds in bytes per second.
- Basis: the D54 note says about 3-5x (estimate from xz/gzip enwik9 figures, not your corpus). 2x is a floor under that band so a broken setup fails. It is not an enwik9 measurement. No minimum bytes per second is set. The spec gives no speed number. You still log the speeds.

### D54-2. QA drop

- Metric: QA score for float codes minus QA score for integer codes, on the same leaves. Use one score, exact match or F1.
- Threshold: the drop is at most 5 percentage points. APPROVED. Estimate.
- How measured: same questions, same leaves, both code types. Subtract the scores.
- Basis: 5 points is a judgment. A small drop stays visible. A large drop stops the integer path. No paper in this plan states this number.

### D54-3. Decode hashes

- Metric: count of codes whose second decode hash differs from the stored decode-output hash.
- Threshold: 0 mismatches. APPROVED.
- How measured: on the pinned node, decode every code in the test set again. Compare hashes. Also log the fidelity distribution.
- Source: D54 says stored codes are bit-exact and each code has a decode-output hash. The number 0 is that claim. It is not a measured match rate. Do not set a fidelity cutoff in this line. You set that cutoff after you see the distribution.

### D54-4. Index flips

- Metric: count of codebook index flips between the M1 encode and the PC encode, on the same leaves.
- Threshold: record the count. Do not fail P0 on that count. APPROVED.
- How measured: encode the same synthetic leaves on both machines with the same codebook hash. Count positions that differ. Also log a float-drift summary. Float drift is a record. It is not a fail by itself. Index flips are a record. They are not a P0 fail.
- Source: D54 makes the PC the only encoder. The owner approved this record rule on 25 Nov 2026. It is not a measured flip rate.

## Sources

- Design Spec v0.6, and the 25 Nov 2026 note for D52, D53, and D54 (v0.8 / v0.8.1)
- Qwen3-8B-Base: https://huggingface.co/Qwen/Qwen3-8B-Base
- Qwen3-8B-Base config.json (current main, read 25 Nov 2026): https://huggingface.co/Qwen/Qwen3-8B-Base/raw/main/config.json
- candle-core 0.11.1: https://crates.io/crates/candle-core/0.11.1
- candle-core `Device::new_cuda` source page labeled 0.11.1: https://docs.rs/crate/candle-core/latest/source/src/device.rs
- candle installation: https://huggingface.github.io/candle/guide/installation.html
- candle Windows `cl.exe` report: https://github.com/huggingface/candle/issues/2241
- llama.cpp `include/llama.h`: https://github.com/ggml-org/llama.cpp/blob/master/include/llama.h
- llama.cpp CLI README: https://github.com/ggml-org/llama.cpp/blob/master/tools/cli/README.md
- llama.cpp master tip read 25 Nov 2026: https://github.com/ggml-org/llama.cpp/commit/0cac1220e35a25fcfbe58e115ee2282a2de76142
- CUDA on WSL user guide: https://docs.nvidia.com/cuda/wsl-user-guide/
- CUDA runtime `cudaHostAlloc`: https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__MEMORY.html
- WSL `.wslconfig`: https://learn.microsoft.com/en-us/windows/wsl/wsl-config
- Laya Experts: https://huggingface.co/goku-san/laya-experts
- GLiNER PII base: https://huggingface.co/knowledgator/gliner-pii-base-v1.0
- openpii-1.5m: https://huggingface.co/datasets/ai4privacy/pii-masking-openpii-1.5m
- pii-masking-400k (do not use): https://huggingface.co/datasets/ai4privacy/pii-masking-400k
- keyring crate: https://crates.io/crates/keyring
