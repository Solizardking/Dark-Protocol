# R-2 window cap (`a_window_cap`) — counterexample replay

Design: `risk_gate.sv`, top `risk_gate`, default parameters, built with `-D DEMO_CAP_BUG`
(as in `aristotle.f`). `risk_gate.sv` is unmodified.

## Shortest counterexample

Inputs are applied before the rising edge of `clk` and sampled at it. "spent (sampled)"
is the value of `spent` seen at that edge (before the edge updates it), which is what
`a_window_cap` checks.

| rising edge | rst_n | req_valid | req_notional | window_tick | loss_valid | loss_amt | owner_reset | spent (sampled) | spent after the edge |
|---|---|---|---|---|---|---|---|---|---|
| 0 (reset) | 0 | 0 | 0 | 0 | 0 | 0 | 0 | (power-on value) | 0 |
| 1 | 1 | 1 | 500000 | 0 | 0 | 0 | 0 | 0 | 500000 |
| 2 | 1 | 1 | 500000 | 0 | 0 | 0 | 0 | 500000 | 1000000 |
| 3 | 1 | 1 | 500000 | 0 | 0 | 0 | 0 | 1000000 | 1500000 |
| 4 | 1 | 1 | 500000 | 0 | 0 | 0 | 0 | 1500000 | 2000000 |
| 5 | 1 | 1 | 500000 | 0 | 0 | 0 | 0 | 2000000 | **2500000** |
| 6 | 1 | any | any | any | any | any | any | **2500000 > 2000000 — `a_window_cap` fails** | |

At edge 5, `spent_base = 2000000`, so `fits = (spent_base <= MAX_WINDOW_SPEND)` is still true
(the `DEMO_CAP_BUG` check ignores the incoming request), the 500000 request is granted, and
`spent` becomes 2500000. The violation is visible from the very next rising edge on, and
`spent` then stays at 2500000 until a `window_tick`.

This is the shortest possible: each grant adds at most `MAX_NOTIONAL = 500000`, so at least
five grants after reset are needed to exceed 2000000, and a violation can be observed only
at the rising edge after the fifth grant.

## Files

- `tb_r2_window_cap.sv` — directed testbench (no randomness) driving the inputs above.
- `r2_window_cap_cex.vcd` — waveform of the replay.
- `r2_window_cap_replay.log` — simulator output of the replay: the RTL assertion
  `a_window_cap` (risk_gate.sv line 75) fires at the 6th edge after the reset edge, and the
  testbench's own check reports `spent = 2500000`.

## Reproduce (Verilator 5.052)

```
verilator --preproc-token-limit 200000 +1800-2017ext+sv --binary --timing --trace --assert \
  -DDEMO_CAP_BUG --Mdir sim/obj_dir_r2 --top-module tb_r2_window_cap \
  risk_gate.sv sim/tb_r2_window_cap.sv
./sim/obj_dir_r2/Vtb_r2_window_cap +verilator+error+limit+100
```

Run from the project root. `+verilator+error+limit+100` keeps the simulation running past
the assertion failure so that the testbench can print its report and close the VCD.
