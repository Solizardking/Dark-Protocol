<div align="center">

[![Typing SVG](https://readme-typing-svg.demolab.com?font=Share+Tech+Mono&size=18&duration=2800&pause=900&color=00FF41&center=true&vCenter=true&width=760&lines=Solana+settles.+TEEs+compute.+Digests+only.;Shielded+notes+on+devnet.+Mainnet+is+not+deployed.;Don%27t+trust+the+machine.+Verify+the+proof.;Alpha+software.+Unaudited.+No+real+funds.)](https://github.com/Solizardking/Dark-Protocol)

<img src="dark-protocol-program/assets/banner.svg" alt="Dark Protocol" width="900"/>

[![npm](https://img.shields.io/npm/v/@openclawdsol/dark-protocol-sdk?color=00ff41&label=%40openclawdsol%2Fdark-protocol-sdk&logo=npm&logoColor=white&style=for-the-badge)](https://www.npmjs.com/package/@openclawdsol/dark-protocol-sdk)
[![npm](https://img.shields.io/npm/v/@openclawdsol/dark-tee-agents?color=9945FF&label=%40openclawdsol%2Fdark-tee-agents&logo=npm&logoColor=white&style=for-the-badge)](https://www.npmjs.com/package/@openclawdsol/dark-tee-agents)
[![npm](https://img.shields.io/npm/v/@openclawdsol/dark-protocol?color=ff00ff&label=%40openclawdsol%2Fdark-protocol&logo=npm&logoColor=white&style=for-the-badge)](https://www.npmjs.com/package/@openclawdsol/dark-protocol)

[![Solana](https://img.shields.io/badge/Solana-9945FF?style=for-the-badge&logo=solana&logoColor=white)](https://solana.com)
[![Anchor](https://img.shields.io/badge/Anchor-0.32.1-blueviolet?style=for-the-badge)](https://www.anchor-lang.com)
[![Rust](https://img.shields.io/badge/Rust-2021-orange?style=for-the-badge&logo=rust&logoColor=white)](https://www.rust-lang.org)
[![License](https://img.shields.io/badge/License-Apache%202.0-00ff41?style=for-the-badge)](LICENSE)
[![Status](https://img.shields.io/badge/Status-Alpha-ff6600?style=for-the-badge)](SECURITY.md)
[![Devnet](https://img.shields.io/badge/Note%20pool-devnet-9945FF?style=for-the-badge&logo=solana&logoColor=white)](https://orbmarkets.io/address/E8zL7h9qHjC7sMf2WCYhdqS5iLkYhPJ9yAhTfevo74jm)

**Solana settles. TEEs compute. Digests only.**

A note pool, a TypeScript wallet SDK, and a TEE-agent package.
The note pool is alpha. It is not a private mainnet bank.

[Note pool](dark-protocol-program/README.md) · [Programs](#programs) · [npm](#npm) · [Clawd](#clawd) · [Security](#security)

</div>

[Dark x402 article](https://protocol.darkx402.com/dark-protocol/article) · [Reproduce the circuit and check the proof evidence](research/privacy/ARTICLE.md)


---

```
╔══════════════════════════════════════════════════════════════════╗
║  "Privacy is necessary for an open society in the electronic    ║
║   age. We cannot expect governments, corporations, or other     ║
║   large, faceless organizations to grant us privacy...          ║
║   We must defend our own privacy if we expect to have any."     ║
║                           — A Cypherpunk's Manifesto, 1993      ║
╚══════════════════════════════════════════════════════════════════╝
```

Dark Protocol is the Solana-side workspace for that idea: a shielded-note
program, Sapling-shaped keys in TypeScript, and an agent package that can
attach a Solana Attestation Service credential to a quote.

The quote has to be the quote you actually verified. A `local-dev` signature
is not a TEE. A stored ciphertext is not a hidden balance when `amount` sits
beside it in the clear. This README names the programs and packages that are
in the tree, and the cluster status read from public RPC on **13 November 2026**.

---

---

## November 2026 — the rewrite, formal verification, and the funding ask

The current protocol lives in [`dark-protocol/`](dark-protocol/) and is a
different, newer system than the earlier program below: a Groth16 /
BN254 / Poseidon **shielded SOL pool with real on-chain proof
verification**, built by rewriting the Dark DeFi programs after an audit
found placeholder proof code in the old ones.

**Where it stands (2026-11-19):**

- **Devnet: live and rehearsed end to end.** Program
  `2GmpuVGfFVfhiqUWrrhkkWBk3i8TpbTuqyiZNXETA5kL`, deployed bytes
  hash-identical to the in-tree artifact. Deposits land at ~34.7K CU,
  withdraws at ~125–131K CU (native `sol_poseidon` syscall — see
  [`dark-protocol/docs/POSEIDON-COST.md`](dark-protocol/docs/POSEIDON-COST.md));
  replay, tamper, and drain attempts were all rejected on-chain with the
  designed errors. Full record:
  [`dark-protocol/docs/W5-REHEARSAL.md`](dark-protocol/docs/W5-REHEARSAL.md).
- **Mainnet: not deployed.** Two gates remain — a production MPC
  ceremony for the verifying key (Hermez ptau at power 2^15, drand
  beacon, five contributors; kit in
  [`dark-protocol/zk/ceremony/`](dark-protocol/zk/ceremony/), decision
  brief in
  [`dark-protocol/docs/CEREMONY-DECISION-BRIEF.md`](dark-protocol/docs/CEREMONY-DECISION-BRIEF.md))
  and formal verification.
- **The public explainer** is [protocol.darkx402.com](https://protocol.darkx402.com/)
  (also at [darkx402.com/dark-protocol](https://darkx402.com/dark-protocol));
  its source is in [`site/`](site/), including the long-form article
  ["A Year of Building Private Solana — and the Proof We Ran Out of Fuel to Finish"](site/article.md).

### Formal verification — and what we are asking for

Seven properties of the pool program are specified for **Harmonic
Aristotle** (Rust → Lean): no UB / no panics, lamport conservation,
withdraw gating, deposit binding, authority impotence, withdraw
progress + error classification, and Merkle root/frontier integrity.
Full spec: [`dark-protocol/aristotle/dark-protocol_spec.md`](dark-protocol/aristotle/dark-protocol_spec.md).

The pilot ran on 2026-11-18 on a 500-credit grant. It consumed the
grant in ~2 hours and ended **OUT_OF_BUDGET: all seven properties
unresolved — none proved, none refuted, no counterexamples.** That is
an unfinished proof, not a failed one. The complete run record is in
[`dark-protocol/aristotle/`](dark-protocol/aristotle/).

**The ask:** we are seeking sponsorship in **Harmonic Aristotle
credits** — estimated **$1,000–$2,000** — to finish verifying the
remaining properties (deposit binding is now proved — see below).
Formal verification is the last technical gate before
the MPC ceremony and any mainnet conversation: confidential compute,
private AI inference, and perpetual trading on Solana should not hold
other people's money on the strength of tests alone.

### First result — deposit binding PROVED (2026-12-05)

A dedicated Aristotle project, `dark-protocol-p4-deposit-binding`
(`2180d381-18d6-4ca8-a1d8-6053aa24aae7`), has completed: the property
**`dark_protocol.deposit.binding`** (`src/lib.rs:130`) is **PROVED** —
the amount in a deposit is mathematically sealed to the note it
creates (the NEW-1 property).

The boundary, stated exactly:

- The proof accepts the call-history parts of the property at the
  level of the calls `deposit` makes to its callees' stated contracts
  — each contract call recorded once, in order. (The run's clarifying
  question, ID `9bac1e26-4c6e-5e4f-a5d5-ff626fe0284d`, was answered
  with option 2.) The PROVED verdict stands under that documented
  boundary.
- The verdict comes from the project's final task
  `1da23066-b7d3-4566-b10e-2ae7218a901d` (COMPLETE). An earlier
  task in the same project, `26917e95`, ended COMPLETE_WITH_ERRORS
  with two parts unresolved.
- The verdict covers the Rust source built in release mode for
  x86-64 Linux under Harmonic's rustc 1.97.0-nightly semantics.
  It is **not** a proof about the `target_os = "solana"` build (its
  target-dependent dependency code is covered only by the stated
  contracts) and **not** a proof about the deployed on-chain artefact.
- `sol_poseidon` and the alt_bn128 / Groth16 verifier path are stated
  contracts and assumptions in the specification — not proved facts.

The claim, exactly: **deposit binding is formally verified under
documented assumptions.** The broader pilot suite (project
`dark-protocol-pilot`, `4d9bdb7f-7176-492d-9e31-219601fc0f30`) is
a separate track: its runs have ended (latest task `1823f67b`,
COMPLETE_WITH_ERRORS) with all seven of its properties unresolved (API: FAILED / INCOMPLETE),
so it has produced no verdicts.

### Formal verification — Certora track (2026-11-24)

A second, independent verification track is now built for the same
seven properties, this time for the **Certora Prover** (CVLR specs over
the compiled SBF program):

- **Spec suite built:** 37 rules across the seven properties
  (no-panics 5, conservation 7, withdraw gating 5, deposit binding 9,
  authority impotence 3, progress / error classification 3, root
  integrity 5), under six documented assumptions — the Poseidon and
  Groth16 syscalls are summarized, not modelled. Spec infrastructure
  only: with the feature off, the production build is
  instruction-identical. Full record:
  [`dark-protocol/programs/dark-protocol/src/certora/RESULTS.md`](https://github.com/Solizardking/dark-protocol/blob/feat/certora-cvlr-specs/dark-protocol/programs/dark-protocol/src/certora/RESULTS.md)
  (branch `feat/certora-cvlr-specs`).
- **Both compile gates pass** — host `cargo check --features certora`
  and `cargo certora-sbf` (Certora platform-tools v1.53).
- **The specs are tied to the deployed program, not just the source.**
  We dumped the deployed devnet program read-only from its ProgramData
  account: the trimmed ELF is 278,040 B, sha256
  `9718797889ab59d20bb721e4f6c15eaef0c24a2b86c4ee5e377b09fe6d63debb` —
  byte-identical to the final rehearsal artifact — and a fresh
  rebuild's `.text` instruction stream (30,218 instructions) differs
  from it in zero instructions; the only difference anywhere is
  embedded panic-location path strings. Future verdicts can therefore
  be stated against the deployed program's logic.
- **First proof run submitted — no verdicts yet.** The deposit-binding
  group (P3, 9 rules) went to the Certora Prover on 2026-11-24
  ([job dcd7c7e674f6422d8fd1666e6a91e40d](https://prover.certora.com/output/7499856/dcd7c7e674f6422d8fd1666e6a91e40d)).
  All 9 rules returned **UNKNOWN**: the prover stopped at its
  rule-encoding stage with a stack-frame limit error ([6000]) — the
  program's account-deserialization frames (flagged in the v1.53 frame
  analysis at Pool ≈9,088 B, TransferAccounts ≈5,696 B) exceed the
  encoder's 4,096-byte frame-offset limit. No rule was proven or
  refuted: this is a prover/toolchain limit hit before any rule could
  be judged, not a finding about the program, and the seven properties
  remain unproven until a prover run says otherwise. Next step:
  resolve the encoder limit with Certora / the toolchain, then
  re-run. Full record in RESULTS.md on `feat/certora-cvlr-specs`
  (commit `9c6e57d1b`).
- **Companion track:** the RedPill verifier suite's first Certora runs
  stopped at the same stage — rule-encoding failures on harness code,
  all rules UNKNOWN.

### Integrations in progress

- **Crossmint** — fiat on-ramp with private delivery (card → USDC →
  shielded deposit), built and deployed on the Dark hub; one key-scope
  step from its first live order.
  [docs/integration/CROSSMINT_INTEGRATION.md](docs/integration/CROSSMINT_INTEGRATION.md)
- **Helius Privacy Rings (SPR)** — a second shielded-balance layer:
  client, explorer, and a Dark Protocol private wallet are built; the
  shielded swap rail is designed and gated on a devnet proof plan.
  [docs/integration/HELIUS_PRIVACY_RINGS.md](docs/integration/HELIUS_PRIVACY_RINGS.md)


## Programs

The current note pool is one program. The shielded wallet is not a second id.

| Role | Address | Devnet | Mainnet |
| --- | --- | --- | --- |
| Note pool `dark_protocol_program` | [`E8zL7h9qHjC7sMf2WCYhdqS5iLkYhPJ9yAhTfevo74jm`](https://orbmarkets.io/address/E8zL7h9qHjC7sMf2WCYhdqS5iLkYhPJ9yAhTfevo74jm) | Executable upgradeable program. Authority `AAqkn72VgkZqFbWggn9SvzjzMRW5zsZrTe5VZKu9DwaM` | No account |
| Solana Attestation Service (vendored) | [`22zoJMtdu4tQc2PzL74ZUT7FrwgB1Udec8DdW4yw4BdG`](https://orbmarkets.io/address/22zoJMtdu4tQc2PzL74ZUT7FrwgB1Udec8DdW4yw4BdG) | Executable | Executable |
| `clawd_stake` | [`5bp3bDnWYdjiYyB99XWWi6h8ga2wnB1TxuRUb4VNJrTn`](https://orbmarkets.io/address/5bp3bDnWYdjiYyB99XWWi6h8ga2wnB1TxuRUb4VNJrTn) | Executable | No account |
| `agent_minter` | [`agnmDKzZkv63sRhPFvm3iWpxaopgTRcohXA6CSYSXvQ`](https://orbmarkets.io/address/agnmDKzZkv63sRhPFvm3iWpxaopgTRcohXA6CSYSXvQ) | Executable | Executable |
| `solana_gpt_oracle` | [`LLMrieZMpbJFwN52WgmBNMxYojrpRVYXdC1RCweEbab`](https://orbmarkets.io/address/LLMrieZMpbJFwN52WgmBNMxYojrpRVYXdC1RCweEbab) | Executable | Executable |
| `mpl_core_nft_staking` | [`7AFH2R2vAowRbYxLJnS5eRazZxQyHcMD9VTJKEFsjpdZ`](https://orbmarkets.io/address/7AFH2R2vAowRbYxLJnS5eRazZxQyHcMD9VTJKEFsjpdZ) | Executable | No account |
| `solana_ai_inference` | `3xFBRCtk5hxeLWzHvwyDg2B67RHoA9JFTKmHPzzccBVc` | No account | No account |
| `token_launcher` | `funvWGBmpr8N7pTNqpxkWPgWnQbL3Yr5vzCHNJT2YkL` | No account | No account |

"Executable" means the account is owned by the upgradeable loader. It does not
mean the deployed bytes were diffed against this commit, and it does not mean
the program is safe to custody funds.

### Retired ids

These devnet programs are still executable. Their program-id keypairs were
published in an older `docs/reference/PROGRAM_INFO.md`. Do not build new
transactions against them.

| Legacy | Address | Why it is retired |
| --- | --- | --- |
| dark-protocol | `3KWLFYco7T2rUZkzjSSthjHGmbWmo9HAsRmvupDTomGC` | Published program-id keypair. Devnet upgrade authority `5m8qxm4j75VQCv34oUThE5QNbKJG7KHfd85NdK4dVagS`, recorded in-repo as unaccounted-for. On mainnet this address is a system account, not a program. |
| shielded-wallet | `4753b1cCrPzwr7taWWD8yrcM8dc98fTR7wCFdv1TsAbg` | Same class of leak. Same devnet upgrade authority. No mainnet account. |

CLAWD-TEE proof storage lives in a separate repository,
[Solizardking/clawd-tee](https://github.com/Solizardking/clawd-tee)
(public cut: [Solizardking/tea](https://github.com/Solizardking/tea)).
The IDL and gateway default program id is
`BnoUSPTE88ebzLb74RAnTogddDMzyBPtkmKxiRoRJG4L`.
The same 13 November 2026 RPC read found no account for it on devnet or mainnet.

---

## npm

Published names. The old `@dark-protocol/sdk` and `@dark-protocol/tee-agents`
import paths are not the packages in this repo.

```bash
npm install @openclawdsol/dark-protocol-sdk
npm install @openclawdsol/dark-tee-agents
npm install @openclawdsol/dark-protocol
```

| Package | Version | Path | Job |
| --- | --- | --- | --- |
| [`@openclawdsol/dark-protocol-sdk`](https://www.npmjs.com/package/@openclawdsol/dark-protocol-sdk) | 0.3.1 | `packages/sdk` | `ShieldedWallet`, Sapling HD keys, note encryption, Jupiter swap helper, price oracle |
| [`@openclawdsol/dark-tee-agents`](https://www.npmjs.com/package/@openclawdsol/dark-tee-agents) | 0.1.0 | `packages/tee-agents` | `ClawdTeeAgent`, SAS credential helpers, x402 payment types |
| [`@openclawdsol/dark-protocol`](https://www.npmjs.com/package/@openclawdsol/dark-protocol) | 0.2.0 | `packages/protocol` | Low-level client, program-id map |
| [`dark-defi`](https://www.npmjs.com/package/dark-defi) | 0.2.1 | `packages/dark-defi` | Umbrella re-export |
| `sas-lib` | 1.0.11 | `packages/sas-lib` | Local workspace. Not the npm name to install for SAS itself |
| `dark-x402-terminal` | 1.0.0 | `packages/terminal` | Interactive CLI |

```typescript
import { ShieldedWallet, SaplingUtils } from "@openclawdsol/dark-protocol-sdk";

const { wallet, mnemonic } = await SaplingUtils.generateWallet();
console.log(wallet.getDefaultAddress().toBase58());

// demoMode does not submit a mainnet transaction.
const shielded = await ShieldedWallet.create({ network: "devnet", demoMode: true });
```

`SaplingUtils` derives keys in TypeScript. The note-pool program does not
verify those keys. Placeholder Groth16 proofs and the hash-approximated Jubjub
math are called out in the SDK security notes. Treat devnet and `demoMode` as
the supported surfaces.

---

## Note pool

Full instruction layout, account sizes, events, and error codes:
[`dark-protocol-program/README.md`](dark-protocol-program/README.md).

```
deposit(amount, commitment, enc_ct, out_ct, eph_key)
        │
        ▼
   Pool vault PDA holds the SOL
   ShieldedNote PDA stores the ciphertext AND the amount AND the owner
        │
        ├── withdraw(nullifier, amount)  → owner signs, SOL to any recipient
        ├── shielded_transfer(...)       → owner signs, two new notes with named owners
        └── post_ciphertext(...)         → sender attaches each output's ciphertext
```

`initialize`, `deposit`, `withdraw`, `shielded_transfer`, and `post_ciphertext`
are the whole instruction set. Commitments are 32 client-supplied bytes. The
program does not open them. Nullifiers are stored so the same 32 bytes cannot
be reused. Each note records an `owner`. `withdraw` and `shielded_transfer`
fail with `NotNoteOwner` unless that owner signs. That's an ordinary
signature check, not a zero-knowledge proof, and the owner is public.

> **Deployed binary:** the ownership check is in the source on `main`. The
> program at `E8zL7h…` on devnet has **not** been upgraded and still runs the
> older code, which has no owner check. Treat devnet notes as spendable by
> anyone until it is redeployed.

**Program ID:** `E8zL7h9qHjC7sMf2WCYhdqS5iLkYhPJ9yAhTfevo74jm`

```toml
[programs.localnet]
dark_protocol_program = "E8zL7h9qHjC7sMf2WCYhdqS5iLkYhPJ9yAhTfevo74jm"
```

---

## Clawd

`ClawdTeeAgent` in `@openclawdsol/dark-tee-agents` is the in-repo agent:
sealed conversation types, a policy check before a swap, and a SAS-shaped
receipt struct. Anchoring that receipt is a separate call to
`DarkAttestationService`.

```typescript
import { ClawdTeeAgent, verifyClawdQuote } from "@openclawdsol/dark-tee-agents";

const clawd = ClawdTeeAgent.spawn({
  agentId: "clawd-alpha",
  owner: ownerAddress,
  model: "dstack/claude-opus-tee",
  network: "solana-devnet",
});

// Default provider is local-dev: the quote is signed by a key this process just generated.
verifyClawdQuote(clawd, { allowedProviders: ["local-dev"] });
```

Offline walkthrough from the repo root:

```bash
npm run clawd:demo
```

Hardware attestation is a different path. Pass a quote from SGX, SEV-SNP, or
dstack through `importHardwareQuote`, and check it against that vendor's
attestation service before treating the measurement as hardware evidence.
CLAWD-TEE's gateway does the same kind of split: a stub TDX quote is not
submitted to Intel Trust Authority and is not labeled verified.

SAS program used by the agent package:
`22zoJMtdu4tQc2PzL74ZUT7FrwgB1Udec8DdW4yw4BdG`.

---

## Formal verification

We're asking the Solana Foundation for formal-verification credits. The page is at
[protocol.darkx402.com/solana-foundation](https://protocol.darkx402.com/solana-foundation),
and the full scope (components, properties, candidate tooling, sources) is in
[docs/FORMAL_VERIFICATION.md](docs/FORMAL_VERIFICATION.md). One property is proved: deposit
binding (`dark_protocol.deposit.binding`), under stated assumptions. The other pilot properties
have no verdict. The site source and Worker are in [`site/`](site/README.md), and the results
bundle and explorer are in [`proofs/`](proofs/README.md) and [`web/proofs/`](web/proofs/README.md).

---

## Security

<div align="center">

```
┌─────────────────────────────────────────────────────┐
│  In the TypeScript SDK                              │
│  Note payloads can be encrypted with ChaCha20-Poly1305
│  Spend keys and viewing keys are separate structs   │
│  Diversified addresses are derived client-side      │
└─────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────┐
│  Not true of v1                                    │
│  Jubjub is a hash approximation                     │
│  ZK proofs are placeholders                         │
│  On-chain amount and depositor are public           │
│  Spends are signature-gated, not ZK-proven          │
│  No audit                                           │
└─────────────────────────────────────────────────────┘
```

</div>

Do not use this on mainnet with real funds.

Report vulnerabilities through GitHub private advisory on this repository.
Do not open a public issue for a live exploit. See [SECURITY.md](SECURITY.md).

---

## Workspace

```bash
npm run build
npm run tee:demo
npm run clawd:demo
npm run terminal
```

```
packages/sdk            @openclawdsol/dark-protocol-sdk
packages/tee-agents     @openclawdsol/dark-tee-agents
packages/protocol       @openclawdsol/dark-protocol
packages/dark-defi      dark-defi
packages/sas-lib        local SAS client
packages/terminal       dark-x402-terminal
dark-protocol-program   Anchor note pool
programs/               other Anchor programs (stake, minter, oracle, SAS vendor tree)
```

---

<div align="center">

Solana settles. TEEs compute. Digests only.

Don't trust the machine. Verify the proof.

[Note pool source](dark-protocol-program/) · [SDK on npm](https://www.npmjs.com/package/@openclawdsol/dark-protocol-sdk) · [TEE agents on npm](https://www.npmjs.com/package/@openclawdsol/dark-tee-agents) · [CLAWD-TEE](https://github.com/Solizardking/clawd-tee)

</div>

## Experimental privacy work

[Withdrawal checks, threshold custody and encrypted quotes](research/privacy/) are for local testing. No production authorization or settlement uses these experiments.
