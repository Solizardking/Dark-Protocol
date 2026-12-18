# Dark Protocol proof receipts

These are published Aristotle verdicts under documented assumptions, not independently replayed implementation proofs or on-chain program attestations. Both concern the x86-64 Linux host release target and refer to source revision `975b1e1f69ef518da8d57913c15e76975e9867ef`.

| Claim | Recorded verdict | Evidence boundary |
| --- | --- | --- |
| `dark_protocol.deposit.binding` | PROVED | [Receipt and replay limits](p4-deposit-binding/RECHECK.md); call ordering is stated at the level of callee contracts. |
| `Spec.AmountToField.amount_to_field_encoding` | PROVED | [Receipt and replay limits](amount-to-field/RECHECK.md); no panic and exact 32-byte big-endian encoding on return, under documented library and memory contracts. |
| `amount_to_field.totality` | UNRESOLVED | [Tooling note](amount-to-field/summaries/8f17875a-cc80-4424-8591-3769628f2569.md); availability of stack space was not established. No counterexample was reported. Not a verified registry entry. |

The public Aristotle downloads do not contain the implementation proofs. Building the public definitions is not equivalent to rerunning those proofs. The independent [Lean amount-encoding package](../lean-dark-encoding/) proves properties of its own model only.

Related tooling: [Son of Anton (aristotle-agent)](https://github.com/Solizardking/aristotle-agent) is the CLAWD operator for Harmonic Aristotle. Harmonic Aristotle issued the original verdicts; the agent is not itself the prover or an independent verifier.
