# D48. Learned handles

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Switch to short learned handle tokens if they win the D4 spike. This revises F8.

Meaning: The prompt carries 1-2 learned tokens per item (estimate). A resolver table maps each token to the full multihash. Exact recall still checks the hash: the exact block carries the full multihash; the resolver decompresses, recomputes sha2-256 or HMAC, and compares before it returns text.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
