# D54. Layered tiers

- Status: Decided on 25 Nov 2026. Design Spec v0.8.
- Selection: Option D. Use layered exact text and facts, integer codebook codes with fidelity scores, and the H4 M1 vs PC drift test in P0. Shared dictionaries use non-PII text only. Do not use delta encoding. KV codes stay node-pinned.

Meaning: Stored text and codes are bit-exact where they must move. Floating-point work stays on the pinned node.

Tiers:

| Tier | Form | Determinism | Ratio |
| --- | --- | --- | --- |
| 0. Exact text | zstd per blob, then AEAD. Optional dictionary from non-PII text only. Each version is stored whole. | Bit-exact everywhere. The hash covers plaintext. | About 3-5x (estimate from xz/gzip enwik9 figures in the decision note). |
| 1. Facts | Canonical facts (subject, relation, object) in TLV. They have their own hashes. The pinned node extracts them. | Bytes are bit-exact everywhere once written. | High for facts. Lossy for nuance. |
| 2. Integer codes | Soft rows become codebook indices (FSQ or residual VQ, picked in P0). Each code has a fidelity score and a decoded-output hash. The codebook is pinned by hash. | Stored codes are bit-exact everywhere. Encoding runs on the pinned node. | 64x target (D22, D33). |
| 3. KV codes and states | Per-layer KV codes (D9) and prefix states (D18) stay float. | Node-pinned. Re-encode on a node, model, or adapter change. | Not counted in the token ratio. |

Codebooks are model weights. The lineage and retrain rules of D37 and D40 apply.

Source: D54 decision note, 25 Nov 2026. This file records the decision. It is not a copy of the spec.
