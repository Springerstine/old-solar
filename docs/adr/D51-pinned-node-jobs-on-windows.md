# D51. Pinned-node jobs on Windows

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Native Windows if candle CUDA builds there in P0; otherwise a separate WSL2 distro with more RAM assigned.

Meaning: Training, summaries and encoders run natively on Windows, with full RAM and pinned memory, and the master key in Credential Manager. If candle CUDA fails on Windows, they move to their own WSL2 distro with a raised .wslconfig memory limit.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
