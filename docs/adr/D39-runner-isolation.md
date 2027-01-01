# D39. Runner isolation

- Status: Accepted in Design Spec v0.6 (25 Nov 2026).
- Selection: PC: GPU tests run in a container with GPU access. M1: tests run as a separate low-privilege user with no real data and no keys. Test code never reaches the master key.

Meaning: Each machine uses the strongest boundary its OS gives for GPU tests. Tests use synthetic data only. They have no path to the keychain, keys.db or the real store.

Source: Design Spec v0.6. This file records the decision line. It is not a copy of the spec.
