---
name: old-solar-ui-ux
description: "Use when you design, change, or review any user-facing surface of old-solar (Rust CLI, spike scripts, result files, logs, and docs)."
---
Load ux-laws and ui-deslop first. This skill adds project rules and never weakens them.

## Surfaces
- CLI: `pkm-harness` has `spec-examples` and `ratio`. It computes token ratios and does not load a model.
- Spike scripts: Bash for Linux, WSL, and Mac; PowerShell for Windows. They write result files to `local/results/`.
- Logs: spike result files record memory, time, return codes, and status.
- Docs: README, P0 plan, decision records, a Mermaid architecture diagram, and plain-language learning notes.
- Planned labeling tool: Label Studio in a local container with no network. It is not a custom screen in this repo.
- The commit tree contains no web, mobile, desktop, Unity, or MCP interface. Future surfaces: TBD: confirm with the owner.

## Users
- The owner runs the spikes on a Windows PC and an M1 MacBook Pro and makes the go or no-go decision.
- The learning notes address a person who is learning architecture for interviews.
- The target design has clients on Linux, Windows, and macOS. The end users of those clients: TBD: confirm with the owner.

## Visual identity or output style
- Plain text. Ratios use `numerator/denominator truncated decimal`, with a decimal truncated to 6 places, not rounded.
- Spike results use `key: value` lines and uppercase status values such as `PREFLIGHT`, `MEASURED`, `BLOCKED`, `PASS`, and `FAIL`.
- Architecture diagrams are Mermaid. Solid arrows show the target data path. Dashed arrows show the week-0 test path.
- Brand colors, fonts, and logo: TBD: confirm with the owner.

## Key components and patterns
- `pkm-harness ratio --original N --codes N --handles N --delimiters N --exact N`: all five flags are required, in this order. Values are non-negative integers.
- `spec-examples` takes no arguments. It starts with the source and says which inputs are estimates.
- CLI results go to stdout. Errors go to stderr as `error: ...`, followed by the usage text for both commands. Success exits with 0. CLI errors exit with 2.
- CLI errors name the problem, for example `missing --original`, `expected --original, found ...`, and `--original must be a non-negative integer`.
- The CLI has no separate help command. The usage text appears only after an error. Future help text: TBD: confirm with the owner.
- Spike 1 defaults to preflight and accepts `--preflight` or `--command` in Bash, and `-Preflight` or `-Command` in PowerShell. An unknown Bash argument prints `unknown argument: ...` to stderr and exits with 2.
- Spike scripts print `Wrote <path>` to name the result file.
- Spike 1 writes `mem_total_kb: unavailable` when memory data is not available.
- The gate review writes a draft memo. It marks missing files `MISSING` and unfinished files `INCOMPLETE`. It does not choose go or no-go.
- MCP output: none exists. Future MCP or JSON output format: TBD: confirm with the owner.

## Tone
- Write short, direct sentences that address the reader as "you", like the existing docs.
- Explain a technical term when you introduce it in a learning note.
- State the limits of each result. Separate estimates from computed values and measured values.

## Accessibility
- Project accessibility requirements: TBD: confirm with the owner.
- Use text labels for diagram meaning, as the architecture doc does when it explains solid and dashed arrows.

## Do
- Keep the labels `estimate` and `computed` with each value that has them. Keep the word `truncated` with each decimal ratio.
- Keep `MEASURED` separate from `PASS`. A documented `FAIL` is a valid outcome: write the error and name the decision id.
- Write spike results under the gitignored `local/results/` and print the output path.
- Label each memory counter and put units in field names, such as `mem_total_kb`.
- Give both the Windows and the Bash command when you document a spike that supports both.
- Use synthetic data in tests, scripts, and examples.
- Point docs to the design spec or decision id instead of copying the full spec. Say when a feature is only a target.

## Don't
- Don't show a preflight, a measurement, or a draft gate memo as a pass or a final decision.
- Don't put personal data or secrets in output, logs, result files, or docs.
- Don't remove the CLI error text or the usage lines that follow it.
- Don't describe the target store, write gate, or pinned node as built in the week-0 skeleton.

## TBD
- Future surfaces.
- End users of the planned clients.
- Brand colors, fonts, and logo.
- Future help text.
- Future MCP or JSON output format.
- Project accessibility requirements.

## Evidence
- `Springerstine/old-solar` at commit `391b90d`: `README.md`, `crates/pkm-harness/src/main.rs`, `crates/pkm-harness/src/lib.rs`.
- Same commit: `docs/P0-plan.md`, `docs/diagrams/architecture.md`, `docs/adr/README.md`, `docs/adr/D52-labeling-tool.md`, `docs/learning/week-0-architecture.md`, `docs/learning/d54-layered-tiers.md`.
- Same commit: `scripts/spikes/README.md`, `scripts/spikes/01-lora-q8-cpu-offload.sh`, `scripts/spikes/01-lora-q8-cpu-offload.ps1`, `scripts/spikes/08-gate-review.sh`, and the file tree.
