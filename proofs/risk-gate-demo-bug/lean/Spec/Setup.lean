module

public import AristotleHWLib.Public.Clocks
public import AristotleHWLib.Public.TraceModel
public import AristotleHWOut.Public.riskgate

open AristotleHWLib

@[expose] public section

namespace risk_gate

variable (Execution : Type) [TraceModel Execution risk_gate.Interface.Snapshot]

/-- Clocks: `clk`. No constraint (free running; it may also stop). -/
def ClockAssumptions (_T : Trace risk_gate.Interface.Snapshot) : Prop := True

/-- Reset assumption requested by the user: `rst_n` is low in the first clock cycle and
high afterwards. Concretely, there is a first rising edge of `clk` (at step `e`); `rst_n`
is low at every step up to and including that edge's sampling step, and high at every
step after it. -/
def ResetAssumption (T : Trace risk_gate.Interface.Snapshot) : Prop :=
  ∃ e : Nat,
    posedge (T (e : Int)).inputs.clk (T ((e + 1 : Nat) : Int)).inputs.clk = true ∧
    (∀ s : Nat, s < e →
      posedge (T (s : Int)).inputs.clk (T ((s + 1 : Nat) : Int)).inputs.clk = false) ∧
    (∀ s : Nat, s ≤ e → (T (s : Int)).inputs.rst_n = 0#1) ∧
    (∀ s : Nat, e < s → (T (s : Int)).inputs.rst_n = 1#1)

end risk_gate
