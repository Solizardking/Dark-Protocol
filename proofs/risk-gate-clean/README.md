# risk_gate (default build): requirements R-1 to R-7

- Aristotle project: `53776146-01eb-4ed0-94dc-333bc86c424c` (quick-risk-gate-clean) , https://aristotle.harmonic.fun/projects/53776146-01eb-4ed0-94dc-333bc86c424c
- Program: risk_gate.sv (hardware risk gate, default parameters W=32, MAX_NOTIONAL=500000, MAX_WINDOW_SPEND=2000000, MAX_LOSS=1000000)
- Source: https://github.com/Solizardking/aristotle-agent @ a71db20 (origin/main at assembly time; file introduced earlier, byte-identical)  (hw/risk_gate.sv)

## Verdicts (exactly as returned by the Aristotle API)

| Property | Status | Failure reason |
|---|---|---|
| `RiskGate.R1_trade_cap` | **PROVED** |  |
| `RiskGate.R2_window_cap` | **PROVED** |  |
| `RiskGate.R3_breaker_blocks` | **PROVED** |  |
| `RiskGate.R4_breaker_sticks` | **PROVED** |  |
| `RiskGate.R5_breaker_trips` | **PROVED** |  |
| `RiskGate.R6_grant_exact` | **PROVED** |  |
| `RiskGate.R6_grant_exact_spent_output` | **REFUTED** |  |
| `RiskGate.R7_loss_monotone` | **PROVED** |  |
| `RiskGate.a_trade_cap_holds` | **PROVED** |  |
| `RiskGate.a_tripped_blocks_holds` | **PROVED** |  |
| `RiskGate.a_window_cap_holds` | **PROVED** |  |
| `RiskGate.c_can_trip_reachable` | **PROVED** |  |

Files: `SUMMARY.verbatim.md` (Aristotle's summary, verbatim), `properties.json`, `project.json`, `assumptions.md`, `RECHECK.md`, `lean/`, `source/`, `spec/`, `sim/`, `questions.json`.
