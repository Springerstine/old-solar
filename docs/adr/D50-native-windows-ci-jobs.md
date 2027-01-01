# D50. Native Windows CI jobs

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: A separate low-privilege Windows user runs the Windows tests: CPU only, synthetic data, no keys.

Meaning: Windows builds and tests (D27) run under their own Windows account. That account cannot read the main user's Credential Manager or the store. Linux GPU jobs stay in the WSL2 container.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
