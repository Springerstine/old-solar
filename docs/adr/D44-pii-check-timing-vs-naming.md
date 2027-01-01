# D44. PII check timing vs naming

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: B. Rules at write, ML check async in quarantine, final name at commit.

Meaning: A write lands in an encrypted staging area outside the append-only log and gets a random ticket ID that cannot be cited. Regex and checksum rules tag it at once. The ML check runs async (batched on the pinned GPU when present). On release the store sets the final name, HMAC if either check flagged the item (D32), else sha2-256, and appends it to the log.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
