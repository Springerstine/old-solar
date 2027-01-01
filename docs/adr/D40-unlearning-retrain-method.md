# D40. Unlearning retrain method

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Restart retraining from the last adapter checkpoint before the forgotten item was first used. Test SISA sharding in P2.

Meaning: Each run saves adapter checkpoints and records the first use of each item. A forget loads the last clean checkpoint and replays training without the forgotten items.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
