# Week-0 architecture, in plain words

You are learning architecture for interviews. This note explains the choices in this revision. It does not explain the whole memory system.

The design lives in Design Spec v0.6. This note points at that spec. It does not copy it.

## One Rust workspace, one small library

The spec chooses Rust from the first day (F17, D2). A Cargo workspace is how Rust keeps many crates in one repository. This week adds one library, `pkm-harness`. Later crates from the spec are absent on purpose. You add a crate when a spike needs it.

The library does two jobs. It builds synthetic samples. It computes the effective-ratio formula from decision D42. The formula is arithmetic. It does not call a model.

You can say this in an interview: "I started with a workspace and one tested library. I did not create empty crates for work I had not de-risked."

The spec also wants a thin slice of the full tree early (F9). That slice is the product shape. This week is the risk-plan shape. Both choices are real. They answer different questions. The product slice asks "does the whole path fit together?" The week-0 slice asks "which risky bet fails first?"

## CPU tests on a local machine

Every change needs a check that does not need your GPU (D23). This repository does not use GitHub CI. Run `cargo fmt`, `cargo clippy`, and `cargo test` on your machine.

The tests also run on your PC and your Mac (D38). GPU tests stay on those machines. Spec section 10 gives the isolation rules. Read them before you run a GPU test.

You can say: "Fast CPU tests run on a local machine. Expensive GPU runs stay on my machines and produce a written record. I did not put GPU tests on a shared runner."

## Decisions stay in the spec

`docs/adr/` has one short file for each decision from D1 through D54. Each file has the id, the title, the selection, and one meaning line. D1 through D51 come from Design Spec v0.6. D52, D53, and D54 were decided on 25 Nov 2026.

This is a pointer. It is a second copy of the decision line, not a second copy of the spec. When the spec changes, you update the ADR line.

D52 and D53 are decided. D52 uses Label Studio in a throwaway offline container. D53 uses local Qwen3-8B as a sanity check only. Read `docs/learning/d54-layered-tiers.md` for D54.

You can say: "I kept one source of truth for decisions. The repo stores short records that point at the spec, so the design cannot fork in silence."

## Spikes before the product

A spike is a small test of one risk. The product code comes after the spike passes, or after you accept a written fail. The scripts in `scripts/spikes/` are the steps you run. This revision does not run them on a GPU. The scripts use synthetic data. They do not ask for a password.

Some pass lines in the spec are numeric. Some are not. The plan lists both. The owner approved the numeric gates on 25 Nov 2026. The PII recall floor is 0.95. LoRA peak host RAM is under 56 GiB. M1-versus-PC codebook index flips are recorded. They are not a P0 fail. D54 makes the PC the only encoder. You can say: "I wrote the kill line before the experiment. The owner approved those lines on 25 Nov 2026."

## Synthetic data only

The CPU tests and the scripts use made-up text. Real personal data stays off the test path and out of git (D39, D46). You can say: "The shared test path never sees real personal data. The private evaluation set stays on a machine I control."

## Sources

- Design Spec v0.6
- Decisions D1-D54 in this repo: `docs/adr/README.md`
- D54 note: `docs/learning/d54-layered-tiers.md`
