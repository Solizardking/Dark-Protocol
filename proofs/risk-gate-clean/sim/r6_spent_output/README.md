# R-6, literal `spent` reading — directed replay on `risk_gate.sv`

This directory replays a counterexample to the *literal* reading of requirement R-6, where
the window spend is read as the `spent` output and `window_tick` is ignored:

> grant is high at the next rising edge exactly when, at this edge, `req_valid` is high,
> `tripped` is low, `req_notional` is nonzero and at most `MAX_NOTIONAL`, and
> `spent + req_notional <= MAX_WINDOW_SPEND`.

The testbench drives the unmodified `risk_gate.sv` (default parameters).

## Files

- `tb_r6_spent_output.sv` — directed testbench (no random stimulus). It prints the sampled
  values at every rising edge and checks the violation, exiting with status 0 and printing
  `CONFIRMED: ...` when it is reproduced (`$fatal` otherwise).
- `r6_spent_output.vcd` — waveform of the run.

## Command line (run from the project root, Verilator 5.052)

```
verilator --preproc-token-limit 200000 +1800-2017ext+sv --binary --timing --trace \
    --Mdir sim/r6_spent_output/obj_dir --top-module tb_r6_spent_output \
    risk_gate.sv sim/r6_spent_output/tb_r6_spent_output.sv
./sim/r6_spent_output/obj_dir/Vtb_r6_spent_output
```

The VCD is written to `sim/r6_spent_output/r6_spent_output.vcd`.

## Trace

Inputs are held constant over each clock cycle (period 10 time units) and sampled at the
rising edge; `loss_valid`, `loss_amt` and `owner_reset` stay 0.

| rising edge | rst_n | window_tick | req_valid | req_notional | `spent` sampled | `grant` after the edge |
|-------------|-------|-------------|-----------|--------------|-----------------|------------------------|
| 0           | 0     | 0           | 0         | 0            | 0               | 0 (reset)              |
| 1           | 1     | 0           | 1         | 500000       | 0               | 1                      |
| 2           | 1     | 0           | 1         | 500000       | 500000          | 1                      |
| 3           | 1     | 0           | 1         | 500000       | 1000000         | 1                      |
| 4           | 1     | 0           | 1         | 500000       | 1500000         | 1                      |
| 5           | 1     | **1**       | 1         | 500000       | **2000000**     | **1**                  |
| 6           | 1     | 1           | 1         | 500000       | 500000          | 1                      |

At edge 5, `tripped = 0`, `spent = 2000000` and `req_notional = 500000`, so
`spent + req_notional = 2500000 > MAX_WINDOW_SPEND = 2000000` and the literal condition is
false. The design nevertheless grants the request: `window_tick = 1` starts a new window,
so the request is checked against a window spend of 0 (`spent_base`), it fits, and at
edge 6 the testbench observes `grant = 1`, `grant_amt = 500000` and `spent = 500000`.

This is the intended `window_tick` behaviour of the RTL, not a hardware bug: it shows that
R-6 must read the window spend as "0 when `window_tick` is high, otherwise `spent`". With
that reading the requirement is stated separately and is not affected by this trace.

Expected output ends with:

```
literal R-6 condition at edge 5 = 0, grant at edge 6 = 1
CONFIRMED: grant=1 at the next edge although spent+req_notional > MAX_WINDOW_SPEND (window_tick=1); the literal spent-output reading of R-6 is violated.
```
