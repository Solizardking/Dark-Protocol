# Assumptions and coverage limits

Quoted or condensed from Aristotle's own summary (SUMMARY.verbatim.md). If any of these fails, the result says nothing about that case.

## Assumed

- **Aristotle:** Clock: none. clk is left free, meaning it may even stop. All requirements are safety properties, so results also hold for a free-running or fair clock. The cover is shown under the stronger condition that clk keeps rising forever.
- **Aristotle:** Reset: rst_n is low at every point up to and including the first rising edge of clk (the reset edge) and high at every point after it. Used for the three assertions, the cover, R-1, R-2, R-5 and R-6.
- **Aristotle:** Power-up: register values before the reset edge are arbitrary. All other inputs are arbitrary on every cycle.
- **Aristotle:** R-1, R-2, R-5, R-6 are checked only at points where rst_n is high (same effect as disable iff (!rst_n)).
- **Aristotle:** R-3, R-4, R-7 need no reset assumption: proved for any rst_n waveform.
- **Aristotle:** Timing: "next edge" means the next rising edge of clk. Delays count rising edges of clk.
- **scope:** Default build only. aristotle.f does not define DEMO_CAP_BUG, so the DEMO_CAP_BUG variant is not covered by this project (see risk-gate-demo-bug).

## Not verified

- Anything outside the default build of risk_gate.sv.
- Two of Aristotle's questions to the owner are unanswered; Aristotle proceeded with the conventions stated above.
