module

public import AristotleHWOut.Public.SVA_riskgate
public import Spec.Setup

open AristotleHWLib

@[expose] public section

namespace risk_gate

variable (Execution : Type) [TraceModel Execution risk_gate.Interface.Snapshot]

/-- R-2 window cap (the RTL assertion `a_window_cap` in `risk_gate.sv`, default parameters,
built with `DEMO_CAP_BUG` defined):

```systemverilog
a_window_cap: assert property (@(posedge clk) disable iff (!rst_n)
    spent <= MAX_WINDOW_SPEND);
```

For every execution of `risk_gate` in which `rst_n` is low in the first clock cycle and
high afterwards (all other inputs arbitrary, `clk` free), the assertion holds at every
rising edge of `clk`. -/
def R2_window_cap : Prop :=
  ∀ T : Execution, ClockAssumptions T → ResetAssumption T →
    risk_gate.SVA.Formula.a_window_cap T

end risk_gate
