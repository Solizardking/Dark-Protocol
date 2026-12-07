## `risk_gate` (default parameters: W=32, MAX_NOTIONAL=500000, MAX_WINDOW_SPEND=2000000, MAX_LOSS=1000000)

Everything below is formally proved in Lean against the unmodified [`risk_gate.sv`](risk_gate.sv), elaborated with `aristotle.f`. That filelist does not define `DEMO_CAP_BUG`, so the result applies to the default build only. The formal statements are in the published `Spec/Setup.lean` and `Spec/Property.lean`.

**Assumptions I added:**
- **Clock:** none. `clk` is left free, meaning it may even stop. All of the requirements are safety properties (none waits an unbounded time), so these results also hold for a free-running or fair clock. The cover is shown under the stronger condition that `clk` keeps rising forever.
- **Reset:** your reset assumption is used for the three assertions, the cover, R-1, R-2, R-5 and R-6. It says `rst_n` is low at every point up to and including the first rising edge of `clk` (that edge is the reset edge) and high at every point after it.
- **Power-up:** register values before the reset edge are arbitrary. All other inputs are arbitrary on every cycle.
- **R-1, R-2, R-5, R-6 checked only where `rst_n` is high:** at the reset edge the registers still hold power-up values, and reset overrides everything. This is the same effect as `disable iff (!rst_n)`.
- **R-3, R-4, R-7 need no reset assumption:** they are proved for any `rst_n` waveform, including reset being asserted again later.
- **Timing:** "next edge" means the next rising edge of `clk`. Delays count rising edges of `clk`.

### Assertions and cover in `risk_gate.sv`
- [`a_window_cap`](risk_gate.sv#L75-L76): **proved.**
- [`a_trade_cap`](risk_gate.sv#L78-L79): **proved.**
- [`a_tripped_blocks`](risk_gate.sv#L81-L82): **proved.**
- [`c_can_trip`](risk_gate.sv#L84-L85): **reachable (proved).** Witness: after the reset edge, one edge with `loss_valid`=1, `loss_amt`=1000000 and `owner_reset`=0; `tripped` rises at the following edge.

### Requirements
- **R-1 trade cap: proved.** At every point after reset (in particular every rising edge), if `grant` is 1 then `grant_amt` is nonzero and at most 500000.
- **R-2 window cap: proved.** At every point after reset, `spent` ≤ 2000000, for any sequence of requests and `window_tick`s.
- **R-3 breaker blocks: proved.** If `tripped`=1 and `rst_n`=1 at a rising edge, then `grant`=0 at the next rising edge.
- **R-4 breaker sticks: proved.** Once `tripped` is 1 it stays 1 at every later point, until a rising edge where `owner_reset`=1 or `rst_n`=0.
- **R-5 breaker trips: proved.** At a rising edge after reset with `loss_valid`=1, `owner_reset`=0 and `loss_total + loss_amt ≥ 1000000` (exact sum, no wrap-around), `tripped`=1 at the next rising edge.
- **R-6 grant is exact: proved for one reading, refuted for another.** Your text says "window spend", and it can be read two ways:
  - **Proved, window spend = 0 when `window_tick` is high, otherwise `spent`** (what the RTL does with `spent_base`, [line 33](risk_gate.sv#L33)). At a rising edge after reset, `grant` is 1 at the next rising edge exactly when `req_valid`=1, `tripped`=0, `req_notional` is nonzero and ≤ 500000, and window spend + `req_notional` ≤ 2000000.
  - **Refuted, window spend = the `spent` output itself.** Counterexample:
    - Four grants of 500000 bring `spent` to 2000000.
    - Then a valid 500000 request arrives with `window_tick`=1.
    - The design grants it, because a new window starts, although `spent + req_notional` = 2500000.
    - Evidence: a Lean proof that this reading is false, plus a replay of the same inputs on the unmodified RTL, which printed `CONFIRMED`. Files: sim/r6_spent_output/tb_r6_spent_output.sv, sim/r6_spent_output/r6_spent_output.vcd, sim/r6_spent_output/README.md (command line and edge-by-edge table).
    - This is a difference in how the requirement is read, not a hardware bug.
- **R-7 no-wrap loss: proved.** Between any two points, `loss_total` (unsigned) does not decrease unless a rising edge in between has `owner_reset`=1 or `rst_n`=0. The saturating add on [line 68](risk_gate.sv#L68) never wraps.

R-6 under the window-spend reading is the only counterexample I found. No other property failed, so there are no other testbenches.

### Proof coverage
The properties together cover all of `risk_gate.sv`, 100% combined. Per property:
- **R-6: 90%.** Only the loss sum ([line 49](risk_gate.sv#L49)) is not covered.
- **R-1, R-2, R-3, R-5, `a_window_cap`, `a_trade_cap`: 60% each.**
  - R-1, R-2 and both cap assertions leave out the loss/breaker logic ([line 49](risk_gate.sv#L49), [lines 63–70](risk_gate.sv#L63-L70)) and `spent_sum` ([line 36](risk_gate.sv#L36)).
  - R-3 leaves out the window-spend datapath ([lines 33–41](risk_gate.sv#L33-L41)) and the loss sum.
  - R-5 leaves out the grant path ([lines 33–46](risk_gate.sv#L33-L46)).
- **R-7: 20%.** Only the loss accumulator is covered.
- **`a_tripped_blocks`: 20%.** The spend and loss datapaths ([lines 33–41](risk_gate.sv#L33-L41), [lines 54–70](risk_gate.sv#L54-L70)) are not covered.
- **R-4: 10%.** Only the `tripped` register is covered.
- **`c_can_trip` cover: 0%.**

### Open questions
I asked you two questions and received no answer.
1. **Which meaning of "window spend" you intended for R-6.** I proved R-6 under one reading and refuted it under the other, so either answer is already settled and nothing is blocked.
2. **Whether checking R-1, R-2, R-5 and R-6 only at edges where `rst_n` is high is acceptable, and whether you also want the `DEMO_CAP_BUG` variant verified.** I used the first convention described above and verified only the default build. If you reply asking for the `DEMO_CAP_BUG` variant, I will verify it next.