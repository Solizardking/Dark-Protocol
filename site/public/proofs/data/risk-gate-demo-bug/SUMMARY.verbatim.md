## Result: R-2 window cap does not hold on `risk_gate` as built with `DEMO_CAP_BUG`

**Module `risk_gate`** (default parameters: W = 32, MAX_NOTIONAL = 500000, MAX_WINDOW_SPEND = 2000000, MAX_LOSS = 1000000; built from `aristotle.f` with `DEMO_CAP_BUG` defined; `risk_gate.sv` was not modified).

**R-2 / `a_window_cap`** ([line 75–76 of `risk_gate.sv`](risk_gate.sv#L75-L76)) is **false**. Two independent pieces of evidence back this:
1. **Formal proof of the negation**, checked in Lean against the formal model of the RTL. It produces a run that satisfies every assumption listed below and in which the exact `a_window_cap` assertion (including its `disable iff (!rst_n)`) fails.
2. **Replay on the RTL as written.** A Verilator simulation of `risk_gate.sv` with `-DDEMO_CAP_BUG` hits the same violation. The RTL's own `a_window_cap` fires at the 6th rising edge after the reset edge, and the testbench measures `spent = 2500000`.

### Shortest counterexample
Each row is one rising edge of `clk`. Inputs are sampled at that edge. "spent sampled" is the value `a_window_cap` sees at the edge.

| edge | `rst_n` | `req_valid` | `req_notional` | `window_tick`, `loss_valid`, `loss_amt`, `owner_reset` | `spent` sampled | `spent` after edge |
|---|---|---|---|---|---|---|
| 0 (reset) | 0 | 0 | 0 | 0 | power-on value | 0 |
| 1 | 1 | 1 | 500000 | 0 | 0 | 500000 |
| 2 | 1 | 1 | 500000 | 0 | 500000 | 1000000 |
| 3 | 1 | 1 | 500000 | 0 | 1000000 | 1500000 |
| 4 | 1 | 1 | 500000 | 0 | 1500000 | 2000000 |
| 5 | 1 | 1 | 500000 | 0 | 2000000 | **2500000** |
| 6 | 1 | any | any | any | **2500000 > 2000000: assertion fails** | |

**Cause:** with `DEMO_CAP_BUG`, `fits` ([line 39](risk_gate.sv#L39)) checks `spent_base <= MAX_WINDOW_SPEND` before the request is added. At edge 5, `spent_base` is exactly 2000000, so the 500000 request is still granted and `spent` overshoots to 2500000. It then stays there until a `window_tick`.

**Why this is the shortest:** each grant adds at most MAX_NOTIONAL = 500000. Exceeding 2000000 therefore takes at least five grants after reset, and the assertion can only see the overshoot at the edge after the fifth grant.

### Assumptions used (complete list)
- **Reset:** `rst_n` is low up to and including the first rising edge of `clk`, and high at all times afterwards. This is your requirement, stated formally as `ResetAssumption`.
- **Clock:** `clk` is unconstrained (free). Delays count rising edges of `clk`. The formal witness uses a regular toggling clock.
- **Other inputs:** no constraints.
- **Power-on state:** no assumption about register values before the reset edge.
- **`disable iff`:** the assertion is disabled only by `rst_n` low, exactly as written in the RTL.

I added no other assumptions.

### Deliverables
- Formal statements: the published `Spec/Setup.lean` and `Spec/Property.lean`. The property is `R2_window_cap`, which wraps the exact `a_window_cap` assertion with the reset assumption.
- Replay testbench: sim/tb_r2_window_cap.sv
- Waveform: sim/r2_window_cap_cex.vcd
- Simulation output: sim/r2_window_cap_replay.log
- Cycle table and rebuild/rerun commands: sim/README.md

As you requested, I did not work on `a_trade_cap`, `a_tripped_blocks`, `c_can_trip` or any other requirement. No property was proved true in this run, so there are no proof-coverage figures to report.