module

public import AristotleHWOut.Public.riskgate
public import AristotleHWLib.Public.Clocks
public import AristotleHWLib.Public.TraceModel

/-!
# `risk_gate` — shared definitions for the specification

All definitions here are stated over the public signals of `risk_gate` (default
parameters `W = 32`, `MAX_NOTIONAL = 500000`, `MAX_WINDOW_SPEND = 2000000`,
`MAX_LOSS = 1000000`).

Time: a trace index `t` is a global step. A rising edge of `clk` "at `t`" is the change of
`clk` from 0 at step `t` to 1 at step `t+1`; the flip-flops sample their inputs at step `t`
and their new values are visible from step `t+1` on.
-/

@[expose] public section

open AristotleHWLib

namespace RiskGate

variable (Execution : Type) [TraceModel Execution risk_gate.Interface.Snapshot]

/-- Clocks: `clk`. No constraint (the clock may stop). Every requested assertion is a
safety property, so it is proved without any assumption on how `clk` toggles; such a
proof also holds for a free-running (fair) clock. -/
def ClockAssumptions (_T : Trace risk_gate.Interface.Snapshot) : Prop := True

/-- `MAX_NOTIONAL` parameter (default value). -/
def MAX_NOTIONAL : Nat := 500000

/-- `MAX_WINDOW_SPEND` parameter (default value). -/
def MAX_WINDOW_SPEND : Nat := 2000000

/-- `MAX_LOSS` parameter (default value). -/
def MAX_LOSS : Nat := 1000000

/-- The `clk` waveform of a trace, at nonnegative steps. -/
def clkWave (T : Trace risk_gate.Interface.Snapshot) : Nat → BitVec 1 :=
  fun t => (T (t : Int)).inputs.clk

/-- `clk` has a rising edge at step `t` (0 at `t`, 1 at `t+1`). -/
def RisingEdge (T : Trace risk_gate.Interface.Snapshot) (t : Nat) : Prop :=
  posedge (T (t : Int)).inputs.clk (T ((t + 1 : Nat) : Int)).inputs.clk = true

/-- The first rising edge of `clk` occurs at step `e`. -/
def FirstRisingEdge (T : Trace risk_gate.Interface.Snapshot) (e : Nat) : Prop :=
  RisingEdge T e ∧ ∀ s, s < e → ¬ RisingEdge T s

/-- Reset assumption requested by the user: `rst_n` is low during the first clock cycle,
i.e. at every step up to and including the first rising edge of `clk` (so the first edge
is a reset edge), and high at every step afterwards. -/
def ResetAssumption (T : Trace risk_gate.Interface.Snapshot) : Prop :=
  ∃ e, FirstRisingEdge T e ∧ ∀ s : Nat, ((T (s : Int)).inputs.rst_n = 0#1 ↔ s ≤ e)

/-- A rising edge of `clk` at step `s` where `owner_reset` or reset (`rst_n` low) is
asserted: the only edges at which the breaker or the loss total may be cleared. -/
def ClearingEdge (T : Trace risk_gate.Interface.Snapshot) (s : Nat) : Prop :=
  RisingEdge T s ∧
    ((T (s : Int)).inputs.owner_reset = 1#1 ∨ (T (s : Int)).inputs.rst_n = 0#1)

/-- The window spend that a request at step `t` is checked against: 0 when `window_tick`
is high (a new window starts), otherwise the current `spent` value. -/
def windowSpend (s : risk_gate.Interface.Snapshot) : Nat :=
  if s.inputs.window_tick = 1#1 then 0 else s.outputs.spent.toNat

/-- The request conditions of R-6 at a sampling step, with the window spend read as
`windowSpend` (accounting for `window_tick`). -/
def GrantConditions (s : risk_gate.Interface.Snapshot) : Prop :=
  s.inputs.req_valid = 1#1 ∧ s.outputs.tripped = 0#1 ∧ s.inputs.req_notional ≠ 0#32 ∧
    s.inputs.req_notional.toNat ≤ MAX_NOTIONAL ∧
    windowSpend s + s.inputs.req_notional.toNat ≤ MAX_WINDOW_SPEND

/-- The request conditions of R-6 at a sampling step, with the window spend read
literally as the `spent` output (ignoring `window_tick`). -/
def GrantConditionsSpentOutput (s : risk_gate.Interface.Snapshot) : Prop :=
  s.inputs.req_valid = 1#1 ∧ s.outputs.tripped = 0#1 ∧ s.inputs.req_notional ≠ 0#32 ∧
    s.inputs.req_notional.toNat ≤ MAX_NOTIONAL ∧
    s.outputs.spent.toNat + s.inputs.req_notional.toNat ≤ MAX_WINDOW_SPEND

end RiskGate
