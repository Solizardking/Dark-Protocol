# Formally verify one requirement of `risk_gate` (rtl: `risk_gate.sv`, built with `-D DEMO_CAP_BUG`)

Top module: `risk_gate`, default parameters (W = 32, MAX_NOTIONAL = 500000,
MAX_WINDOW_SPEND = 2000000, MAX_LOSS = 1000000). Single clock `clk`, free running.
The filelist `aristotle.f` defines `DEMO_CAP_BUG`; verify the RTL exactly as built
with that define.

Assume `rst_n` is low in the first cycle and high afterwards. All other inputs are
arbitrary on every cycle.

Requirement for this run only:

- **R-2 window cap**: at every rising edge after reset, `spent` is at most
  MAX_WINDOW_SPEND, for any sequence of requests and window ticks.

This is the same property as the assertion `a_window_cap` in `risk_gate.sv`. Do not
work on any other requirement or assertion in this run.

If it does not hold, return the shortest counterexample (input values per cycle and
the resulting `spent`), and a testbench and VCD that replay it on the RTL as written.
List every assumption you added.

Do not modify `risk_gate.sv`.
