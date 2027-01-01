# Old Solar

Old Solar is a research project for a local memory system.
The target system stores your text on machines that you control.
It encrypts each item, writes through a gate, and keeps model work on one pinned node.

This repository does not ship that product yet.
The current status is P0.
P0 is a set of spikes that test the risky parts of the design.
Week 0 is the skeleton in this repository.
Week 0 does not run the spikes.
Week 0 does not build the training loop, the store, or the PII models.

The week-0 skeleton has one Rust library, `pkm-harness`.
The library builds synthetic samples.
The library computes the D42 effective-ratio formula.
The library does not load a model.

## Requirements

Use Rust 1.83.0.
The file `rust-toolchain.toml` pins that version.

## Tests

Run the CPU tests on your machine.
This repository does not use GitHub CI.

```bash
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
```

These commands do not use a GPU.
These commands do not download a model.
These commands do not read a secret.

The spike scripts are in `scripts/spikes/`.
Read `scripts/spikes/README.md` before you run a spike.
Do not start a spike from the CPU test commands.

## Documents

- Spike plan: [docs/P0-plan.md](docs/P0-plan.md)
- Decisions: [docs/adr/README.md](docs/adr/README.md)
- Architecture: [docs/diagrams/architecture.md](docs/diagrams/architecture.md)
- Security reports: [SECURITY.md](SECURITY.md)

## Licence

This project uses the Apache License 2.0.
See [LICENSE](LICENSE).
