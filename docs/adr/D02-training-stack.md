# D2. Training stack

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Rust with candle (P0 spike)

Meaning: We write LoRA layers, dequantize-then-matmul, CPU offload and manual recompute in candle 0.11.1.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
