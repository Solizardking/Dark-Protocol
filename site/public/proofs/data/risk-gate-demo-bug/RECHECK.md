# How to re-check

Project: https://aristotle.harmonic.fun/projects/52a2d626-6da2-4d01-bba2-0e2eb9cf89a7
Verdict-bearing task: `4a0ed38f-adc2-4576-949b-e62da0bed620` (status `COMPLETE`)

## 1. Read Aristotle's record (read-only)

```sh
aristotle properties 52a2d626-6da2-4d01-bba2-0e2eb9cf89a7 --json   # compare with properties.json
aristotle show 52a2d626-6da2-4d01-bba2-0e2eb9cf89a7 --task 4a0ed38f-adc2-4576-949b-e62da0bed620 --json
aristotle questions 52a2d626-6da2-4d01-bba2-0e2eb9cf89a7 --json
```

Viewing the project page needs the owner's Aristotle login.

## 2. Check the source hashes

```sh
sha256sum -c source/MANIFEST.sha256   # where a manifest is present
```

Source provenance: https://github.com/Solizardking/aristotle-agent @ a71db20 (origin/main at assembly time; file introduced earlier, byte-identical), hw/risk_gate.sv. sha256 f5579c5a75e90a214dc7610ce4b3e379c1b6d0184312c3b561e811f1262d58c0, identical to the file Aristotle checked.

## 3. Local Lean check

Environment: Lean 4.34.0 (elan), no Mathlib needed; `lake build` with lean/lakefile.toml

Result (run 2026-12-07): PASSED: "Build completed successfully (17 jobs)", about 2 s. Checks that the spec statements compile. The REFUTED verdict is backed by a Lean proof of the negation held by Aristotle plus the replay in sim/ (replay log is Aristotle's; not re-run here because Verilator is not installed on the box).

```sh
cd lean
lake build
```

## What a local check does and does not show

Compiling the public Lean files shows that the property statements are well-formed Lean. The proofs of the implementation are produced and held by Aristotle (Harmonic). A verdict in this bundle means "Aristotle returned this verdict under the stated assumptions", not "you have re-run the proof". Spec/Setup.lean and Spec/Property.lean state the property R2_window_cap. A REFUTED verdict comes with a Lean proof of the negation (held by Aristotle) and a Verilator replay (testbench, VCD and log are included in sim/).
