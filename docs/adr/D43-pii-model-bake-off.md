# D43. PII model bake-off

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: P0 tests Laya Experts pii and knowledgator/gliner-pii-base-v1.0. Keep the one with higher recall on our own data. Loose span edges are acceptable.

Meaning: Both run from Rust on ort. GLiNER runs through gline-rs. Laya needs a one-time ONNX export and a Rust port of its rule-based candidate finder. Over-redaction is safe for shredding, so recall decides. About 2 days of P0 (estimate).

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
