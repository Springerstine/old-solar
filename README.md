# old-solar

Can an AI learn a compressed, encrypted language that uses far fewer tokens, yet recovers a topic's full context from its hash alone?

This repository studies that question. It does not yet show that the answer is yes.

## Motivation

A model pays for every token in a prompt. A long topic uses more of the context window and costs more to send. A short hash would help only if the model can still use the full topic after it sees that hash.

## Hypothesis

A model can learn a compressed, encrypted encoding of a topic. The prompt then carries a hash, or a compressed hash, in place of the original text. From that hash alone, the model recovers the full context of the topic.

## What exists today

This repository holds a skeleton. It does not train a model. It does not store encrypted items. It does not recover context from a hash.

The skeleton has one Rust program, `pkm-harness`. The library builds synthetic text samples. It computes an effective token ratio from counts you pass in. The ratio is original tokens divided by the sum of code tokens, handle tokens, delimiter tokens, and exact text expanded. The decimal form is truncated to 6 places. The program does not load a model.

The command `spec-examples` prints worked ratio examples. Handle sizes in those examples are estimates. The ratios are computed from those inputs. The command `ratio` prints the same formula for counts you pass on the command line.

CPU tests check the sample type, the ratio formula, overflow and zero-denominator cases, and the worked examples.

The repository also contains spike scripts for later measurements. Those scripts cover training with CPU offload, summary checks, a CUDA check, llama.cpp input, handle token cost, crypto-shred, a PII bake-off, and a gate review. The current skeleton does not run those spikes. The training loop, the store, and the PII models are planned. They are not in this skeleton.

## Build and tests

Use Rust 1.83.0.

```bash
cargo build --workspace
cargo test --workspace
```

You can also check format and lint:

```bash
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
```

These commands run on the CPU. They do not download a model. They do not read a secret. This repository does not use GitHub CI.

## Open questions and success

The main open question is whether a model can recover a topic's full context from its hash alone.

Success will be measured by recall of that full context, by tokens saved against the original text, and by failure modes. Failure modes include hash collisions and lossy recovery, where the model returns partial or wrong context.

No recall score, token-savings result, or collision study is published in this repository yet.

## License

This project uses Apache-2.0. See LICENSE.

Report a vulnerability as described in SECURITY.md.
