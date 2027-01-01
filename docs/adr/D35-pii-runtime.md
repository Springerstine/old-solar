# D35. PII runtime

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Rust-only PII on ONNX Runtime (ort). Revised by D43: gline-rs runs the GLiNER candidate; a Rust port of the candidate finder runs Laya Experts pii. The P0 winner ships.

Meaning: The PII model runs in process from Rust. No Python service at run time. P0 keeps the model with higher recall on our own data (D43).

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
