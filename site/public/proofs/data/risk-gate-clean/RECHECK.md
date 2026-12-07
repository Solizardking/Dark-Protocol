# How to re-check

Project: https://aristotle.harmonic.fun/projects/53776146-01eb-4ed0-94dc-333bc86c424c
Verdict-bearing task: `ebffee30-fb1f-4011-88a9-9b89eed5d1fd` (status `COMPLETE`)

## 1. Read Aristotle's record (read-only)

```sh
aristotle properties 53776146-01eb-4ed0-94dc-333bc86c424c --json   # compare with properties.json
aristotle show 53776146-01eb-4ed0-94dc-333bc86c424c --task ebffee30-fb1f-4011-88a9-9b89eed5d1fd --json
aristotle questions 53776146-01eb-4ed0-94dc-333bc86c424c --json
```

Viewing the project page needs the owner's Aristotle login.

## 2. Check the source hashes

```sh
sha256sum -c source/MANIFEST.sha256   # where a manifest is present
```

Source provenance: https://github.com/Solizardking/aristotle-agent @ a71db20 (origin/main at assembly time; file introduced earlier, byte-identical), hw/risk_gate.sv. sha256 f5579c5a75e90a214dc7610ce4b3e379c1b6d0184312c3b561e811f1262d58c0, identical to the file Aristotle checked.

## 3. Local Lean check

Environment: Lean 4.34.0 (elan), no Mathlib needed (files import only Init and the bundled AristotleHW* libraries); `lake build` with lean/lakefile.toml

Result (run 2026-12-07): PASSED: "Build completed successfully (17 jobs)", about 3 s. This checks that the spec statements and generated model compile. The proofs themselves are held by Aristotle and are not in the download.

```sh
cd lean
lake build
```

## What a local check does and does not show

Compiling the public Lean files shows that the property statements are well-formed Lean. The proofs of the implementation are produced and held by Aristotle (Harmonic). A verdict in this bundle means "Aristotle returned this verdict under the stated assumptions", not "you have re-run the proof". Spec/Setup.lean and Spec/Property.lean state the properties. They are statements (definitions); the proofs are held by Aristotle and are not in the download.
