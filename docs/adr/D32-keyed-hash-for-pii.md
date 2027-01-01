# D32. Keyed hash for PII

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: HMAC-SHA256 for PII-flagged items; the HMAC key is shredded on forget

Meaning: A flagged item's name is HMAC(key, text), not SHA-256(text). After forget, no one can test a guess against the name. The flag comes from rules at write plus the async ML check in staging; the name is set at commit (D44).

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
