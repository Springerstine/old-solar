# D46. Labeled PII eval data

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Models pre-label about 200 real items and the owner corrects them. A double-labeled gold subset measures agreement and anchoring (part labeled blind). Synthetic plus injected data for tests, which never see real data. Non-English items included for D45.

Meaning: Rules plus both candidates pre-label a real sample (GLiNER for non-English). The owner corrects each item. A gold subset of about 50 items (estimate) is labeled twice; part of it is labeled blind (no pre-labels) to measure anchoring. Agreement is span F1 (Hripcsak and Rothschild, 2005). Tests use synthetic (local Qwen3-8B plus Faker) and injected sets only.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
