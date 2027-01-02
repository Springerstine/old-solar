# D19. Write-gate policy

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: Quarantine plus human approval for tombstones

Meaning: Passing writes enter quarantine, which is a compressed staging area outside the log (D44). Items get final names and enter the log on release. Deletes and re-parents need a person.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
