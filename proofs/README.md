# Aristotle verification results (Dark Protocol)

Results returned by Aristotle (Harmonic) for four projects. Every verdict below is copied from the Aristotle API exactly as returned. Nothing is upgraded: PROVED means Aristotle proved it **under the assumptions listed**, REFUTED means Aristotle found a counterexample, UNRESOLVED / FAILED means **no verdict**.

**Read this first:** the downloads contain the public specification files and the evidence, not the implementation proofs. Those are held by Aristotle. A local `lake build` checks that the statements compile; it does not re-run the proofs. See each folder's `RECHECK.md`.

| Result | Property | Verdict | Assumptions (short) | Source commit / hash |
|---|---|---|---|---|
| [amount-to-field](amount-to-field/) | `Spec.AmountToField.amount_to_field_encoding` | **PROVED** | Documented behaviour of to_be_bytes, index_mut, copy_from_slice; valid statics; objects < 2^56 bytes; release x86-64 | Dark-Protocol @ 975b1e1 `poseidon.rs` L97-103; slice sha256 443e231b...1aa2 |
| [amount-to-field](amount-to-field/) | `amount_to_field.totality` | **UNRESOLVED (API: FAILED / INCOMPLETE) - no verdict** | Documented behaviour of to_be_bytes, index_mut, copy_from_slice; valid statics; objects < 2^56 bytes; release x86-64 | Dark-Protocol @ 975b1e1 `poseidon.rs` L97-103; slice sha256 443e231b...1aa2 |
| [p4-deposit-binding](p4-deposit-binding/) | `dark_protocol.deposit.binding` | **PROVED** | Spec A1, A2, R1, R2, C1, L1-L3; std behaviour and anchor-lang values (owner-approved); call-history parts at the level of callee contracts; release build, x86-64 Linux; not the Solana target build, not the deployed binary | Dark-Protocol @ 975b1e1, `src/lib.rs` sha256 888eb709...b65b4 (see source/MANIFEST.sha256) |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R1_trade_cap` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R2_window_cap` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R3_breaker_blocks` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R4_breaker_sticks` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R5_breaker_trips` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R6_grant_exact` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R6_grant_exact_spent_output` | **REFUTED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.R7_loss_monotone` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.a_trade_cap_holds` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.a_tripped_blocks_holds` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.a_window_cap_holds` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-clean](risk-gate-clean/) | `RiskGate.c_can_trip_reachable` | **PROVED** | Reset: rst_n low through the first rising edge then high; free clock; arbitrary inputs; default build only (no DEMO_CAP_BUG) | aristotle-agent `hw/risk_gate.sv` sha256 f5579c5a...58c0 |
| [risk-gate-demo-bug](risk-gate-demo-bug/) | `risk_gate.R2_window_cap` | **REFUTED** | Reset as above; free clock; built with DEMO_CAP_BUG (planted bug) | same file, built with `-D DEMO_CAP_BUG` |

## Notes that matter

- **P4 deposit binding.** The verdict comes from task `1da23066-b7d3-4566-b10e-2ae7218a901d` (COMPLETE). The earlier task `26917e95-7b26-46d8-9923-ec1414146ce5` ended COMPLETE_WITH_ERRORS with two parts unresolved (see `p4-deposit-binding/summaries/`). The PROVED verdict follows an owner decision to accept the call-history parts at the level of callee contracts; Aristotle states "There is no theorem tying one execution to its sequence of machine-level calls."
- **amount_to_field.totality** is unresolved. It is not a refutation. The proved encoding result is a separate property.
- **risk_gate clean:** `R6_grant_exact_spent_output` is REFUTED under one reading of "window spend" (a difference in how the requirement is read, as Aristotle states, not a hardware bug). The other reading, `R6_grant_exact`, is PROVED. Two Aristotle questions to the owner are unanswered.
- **risk_gate DEMO_CAP_BUG:** R-2 REFUTED is the expected outcome for a deliberately planted bug; it says nothing against the default build.

For a compact view of the two Dark Protocol verdicts and their limits, see the [receipt index](RECEIPT-INDEX.md).

## Layout

Each folder: `SUMMARY.verbatim.md`, `properties.json`, `project.json`, `meta.json`, `assumptions.md`, `RECHECK.md`, `README.md`, `lean/`, `source/`, `spec/`, `questions.json`, `BUNDLE.sha256`, plus `sim/` and `summaries/` where they apply. `proofs.json` is generated by `scripts/build-proofs-json.mjs` and feeds the explorer in `web/proofs/`.
