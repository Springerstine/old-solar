# D17. KV eviction

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: LFU with aging plus a disk budget the owner sets

Meaning: Keep the most-used caches; counts decay; total size capped.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
