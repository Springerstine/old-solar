# Architecture

This diagram is the target shape from Design Spec v0.6.
Week 0 does not build the store, the gate, or the pinned node.
Week 0 builds the CPU test path only.

```mermaid
flowchart TD
  clients[Clients on Linux, Windows, and macOS]
  gate[Write gate]
  stage[Compressed staging]
  log[Append-only log]
  pin[Pinned node on the 4080 PC]
  ci[CPU tests on a local machine]
  clients --> gate
  gate --> stage
  stage --> log
  log --> pin
  pin --> log
  ci -.-> clients
```

The solid arrows are the target data path.
The dashed arrow is the week-0 test path.
The test path uses synthetic data.
The test path does not read a key.

Source: Design Spec v0.6, section 2. The diagram above is a short form. It is not a copy of the spec.
