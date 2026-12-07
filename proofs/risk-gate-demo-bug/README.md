# risk_gate built with the planted DEMO_CAP_BUG: R-2 window cap

- Aristotle project: `52a2d626-6da2-4d01-bba2-0e2eb9cf89a7` (quick-risk-gate-demo-bug) , https://aristotle.harmonic.fun/projects/52a2d626-6da2-4d01-bba2-0e2eb9cf89a7
- Program: risk_gate.sv (hardware risk gate, default parameters W=32, MAX_NOTIONAL=500000, MAX_WINDOW_SPEND=2000000, MAX_LOSS=1000000)
- Source: https://github.com/Solizardking/aristotle-agent @ a71db20 (origin/main at assembly time; file introduced earlier, byte-identical)  (hw/risk_gate.sv)

## Verdicts (exactly as returned by the Aristotle API)

| Property | Status | Failure reason |
|---|---|---|
| `risk_gate.R2_window_cap` | **REFUTED** |  |

Files: `SUMMARY.verbatim.md` (Aristotle's summary, verbatim), `properties.json`, `project.json`, `assumptions.md`, `RECHECK.md`, `lean/`, `source/`, `spec/`, `sim/`, `questions.json`.
