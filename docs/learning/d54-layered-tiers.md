# Layered tiers, in plain words

D54 is a decided design. The date is 25 Nov 2026. This note explains it. It does not copy the spec.

You cannot make every floating-point step the same on two machines. You can make the stored result the same.

Use four tiers:

1. Exact text. Compress each blob with zstd. Then encrypt it. A shared dictionary may use non-PII text only. Store each version whole. Do not store a delta.
2. Facts. Store a short subject, relation, and object. The bytes stay fixed after you write them.
3. Integer codes. Turn a soft row into codebook numbers. Store a fidelity score and a hash of the decoded output. These numbers can move between machines.
4. KV codes. Leave them as floats. They stay on the pinned node. Build them again if the node, the model, or the adapter changes.

You can say this in an interview: "I could not make the model deterministic on every machine. I made the stored outputs deterministic: integer codes, a fidelity score, and one pinned machine."

The 3-5x ratio on exact text is an estimate in the decision note. It is not a result from this repository.

P0 still has to measure zstd, the codebook, the fidelity hashes, and M1 versus PC drift. Record codebook index flips. They are not a P0 fail. The PC is the only encoder. Those tests are later spikes. This week does not run them.

## Sources

- Decision note for D54, D52, and D53, 25 Nov 2026.
- Design Spec v0.6
