module

public import Spec.Setup
public import AristotleHWOut.Public.SVA_riskgate
public import AristotleHWOut.Public.SVATheorems

/-!
# `risk_gate` — requested properties

Every property quantifies over all executions of `risk_gate` (default parameters). All
inputs other than `clk`/`rst_n` are arbitrary at every step. Power-up register values are
arbitrary. "At a rising edge `t`" means the values sampled at step `t` (just before the
edge); "at the next rising edge" means the values sampled at the next rising edge `u`
(`NextRisingEdge`).
-/

@[expose] public section

open AristotleHWLib

namespace RiskGate

variable (Execution : Type) [TraceModel Execution risk_gate.Interface.Snapshot]

/-! ## Assertions and cover in `risk_gate.sv` (exact generated SVA formulas) -/

/-- `a_window_cap` holds on every execution satisfying the reset assumption.
```systemverilog
a_window_cap: assert property (@(posedge clk) disable iff (!rst_n)
    spent <= MAX_WINDOW_SPEND);
``` -/
def a_window_cap_holds : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    risk_gate.SVA.Formula.a_window_cap T

/-- `a_trade_cap` holds on every execution satisfying the reset assumption.
```systemverilog
a_trade_cap: assert property (@(posedge clk) disable iff (!rst_n)
    grant |-> (grant_amt != '0 && grant_amt <= MAX_NOTIONAL));
``` -/
def a_trade_cap_holds : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    risk_gate.SVA.Formula.a_trade_cap T

/-- `a_tripped_blocks` holds on every execution satisfying the reset assumption.
```systemverilog
a_tripped_blocks: assert property (@(posedge clk) disable iff (!rst_n)
    $past(tripped) && $past(rst_n) |-> !grant);
``` -/
def a_tripped_blocks_holds : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    risk_gate.SVA.Formula.a_tripped_blocks T

/-- `c_can_trip` is reachable: some execution satisfying the reset assumption, with a
free-running (fair) `clk`, hits the cover.
```systemverilog
c_can_trip: cover property (@(posedge clk) disable iff (!rst_n)
    $rose(tripped));
``` -/
def c_can_trip_reachable : Prop :=
  ∃ T : Execution, ClockAssumptions T ∧ RisesInfinitelyOften (clkWave T) ∧
    ResetAssumption T ∧ risk_gate.SVA.Formula.c_can_trip T

/-! ## Requirements R-1 … R-7 -/

/-- **R-1 trade cap.** After reset (at every step where `rst_n` is high, which under the
reset assumption is every step after the reset edge — in particular every rising edge
after reset), if `grant` is high then `grant_amt` is nonzero and at most `MAX_NOTIONAL`. -/
def R1_trade_cap : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    ∀ t : Nat, (T t).inputs.rst_n = 1#1 → (T t).outputs.grant = 1#1 →
      (T t).outputs.grant_amt ≠ 0#32 ∧ (T t).outputs.grant_amt.toNat ≤ MAX_NOTIONAL

/-- **R-2 window cap.** After reset (at every step where `rst_n` is high, in particular
every rising edge after reset), `spent` is at most `MAX_WINDOW_SPEND`, for any sequence of
requests and window ticks. -/
def R2_window_cap : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    ∀ t : Nat, (T t).inputs.rst_n = 1#1 → (T t).outputs.spent.toNat ≤ MAX_WINDOW_SPEND

/-- **R-3 breaker blocks.** For any `rst_n` waveform: if `tripped` is high and `rst_n` is
high at a rising edge `t` of `clk`, then `grant` is low at the next rising edge `u`. -/
def R3_breaker_blocks : Prop :=
  ∀ T : Execution, ClockAssumptions T →
    ∀ t u : Nat, NextRisingEdge (clkWave T) t u →
      (T t).outputs.tripped = 1#1 → (T t).inputs.rst_n = 1#1 →
      (T u).outputs.grant = 0#1

/-- **R-4 breaker sticks.** For any `rst_n` waveform: if `tripped` is high at step `t`, it
is still high at every later step `u`, as long as no rising edge of `clk` in between
(at steps `t ≤ s < u`) has `owner_reset` high or `rst_n` low. -/
def R4_breaker_sticks : Prop :=
  ∀ T : Execution, ClockAssumptions T →
    ∀ t u : Nat, t ≤ u → (T t).outputs.tripped = 1#1 →
      (∀ s : Nat, t ≤ s → s < u → ¬ ClearingEdge T s) →
      (T u).outputs.tripped = 1#1

/-- **R-5 breaker trips.** After reset (at a rising edge `t` where `rst_n` is high): if
`loss_valid` is high, `owner_reset` is low, and `loss_total + loss_amt ≥ MAX_LOSS`
(exact sum, no wrap-around), then `tripped` is high at the next rising edge `u`. -/
def R5_breaker_trips : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    ∀ t u : Nat, NextRisingEdge (clkWave T) t u → (T t).inputs.rst_n = 1#1 →
      (T t).inputs.loss_valid = 1#1 → (T t).inputs.owner_reset = 0#1 →
      MAX_LOSS ≤ (T t).outputs.loss_total.toNat + (T t).inputs.loss_amt.toNat →
      (T u).outputs.tripped = 1#1

/-- **R-6 grant is exact** (window spend accounting for `window_tick`). After reset (at a
rising edge `t` where `rst_n` is high), `grant` is high at the next rising edge `u` exactly
when, at `t`: `req_valid` is high, `tripped` is low, `req_notional` is nonzero and at most
`MAX_NOTIONAL`, and the window spend (0 if `window_tick` is high, otherwise `spent`) plus
`req_notional` is at most `MAX_WINDOW_SPEND` (exact sum). -/
def R6_grant_exact : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    ∀ t u : Nat, NextRisingEdge (clkWave T) t u → (T t).inputs.rst_n = 1#1 →
      ((T u).outputs.grant = 1#1 ↔ GrantConditions (T t))

/-- **R-6 grant is exact, literal `spent` reading.** As `R6_grant_exact`, but with the
window spend read as the `spent` output itself (ignoring `window_tick`). -/
def R6_grant_exact_spent_output : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    ∀ t u : Nat, NextRisingEdge (clkWave T) t u → (T t).inputs.rst_n = 1#1 →
      ((T u).outputs.grant = 1#1 ↔ GrantConditionsSpentOutput (T t))

/-- **R-7 no-wrap loss.** For any `rst_n` waveform: `loss_total` (unsigned) never
decreases from step `t` to a later step `u` unless some rising edge of `clk` in between
(at steps `t ≤ s < u`) has `owner_reset` high or `rst_n` low. -/
def R7_loss_monotone : Prop :=
  ∀ T : Execution, ClockAssumptions T →
    ∀ t u : Nat, t ≤ u →
      (∀ s : Nat, t ≤ s → s < u → ¬ ClearingEdge T s) →
      (T t).outputs.loss_total.toNat ≤ (T u).outputs.loss_total.toNat

end RiskGate
