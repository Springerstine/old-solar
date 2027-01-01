# D45. Non-English text

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Non-English text goes to the GLiNER model (knowledgator/gliner-pii-base-v1.0; its card lists multilingual). If Laya wins D43 for English, both models ship.

Meaning: A language detector routes each item. English goes to the D43 winner. Other languages go to GLiNER through gline-rs. Mixed or low-confidence items go to both (proposal).

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
