# Dark Protocol mainnet release evidence

**Status: no-go for mainnet custody.** The live pool is devnet only. This checklist is preparatory and does not authorize spending, key use, a ceremony, a deploy, or a mainnet transaction.

## Verification work to do first

- Freeze the audited source revision, circuit, dependency lockfiles, verifier-key digest, SBF toolchain, and candidate ELF hash. Record which result attaches to which artifact. A host proof is not an SBF verdict.
- Prioritize withdrawal gating and lamport conservation. For each, record the exact claim, its assumptions, trusted syscall contracts, and the boundary of the target checked. Preserve full proof reports. Unresolved, timeout, or tool error is not a pass. Follow the existing [property spec](../aristotle/dark-protocol_spec.md) rather than changing the statement to obtain a verdict.
- Resolve the Certora SBF encoding blocker with the prover maintainers or choose another reviewable target-evidence route. A successful compile is not a proof. Publish a coverage matrix for the remaining properties and obtain independent review before any production decision.

## After the verification gate

- Freeze the circuit before the production ceremony. Use the [ceremony decision brief](CEREMONY-DECISION-BRIEF.md), approve the operating plan separately, obtain independent transcript verification, and pin the public transcript and final key digest. Rebuild with the production verifying key and rerun checks against the exact resulting artifact.
- Decide upgrade authority custody before release. Prefer a rehearsed multisig over a single deployer; record the quorum and the difference between program-level authority and the loader's upgrade authority.
- Rehearse the exact release artifact on devnet with test funds only. Capture finalized ProgramData readback, hash, allocation, authority, and transaction receipts. Reprice the program, ProgramData, Pool PDA, temporary buffer, and fees using finalized RPC and actual build sizes.
- Keep public copy scoped to the named evidence. No mainnet custody, production safety, anonymity, or full verification claim based on the existing devnet rehearsal. Mainnet execution is a separate decision.
