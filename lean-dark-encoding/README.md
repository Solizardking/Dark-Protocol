# Dark Amount Encoding

A standalone, dependency-free Lean 4 model for the Dark Protocol's unsigned 64-bit lamport amount encoding. The model prepends 24 zero bytes to eight big-endian digits. Lean proves that it emits 32 bytes, each below 256, decodes back to the input, and represents a canonical BN254 scalar. These are theorems about the Lean model, not a translation of the Rust implementation or an attestation of sBPF or deployed bytes.

Run from this directory with the pinned Lean toolchain:

```sh
lake build
lake env leanchecker DarkAmountEncoding
```

The separately published [Aristotle receipt index](../proofs/RECEIPT-INDEX.md) distinguishes the two host-side verdicts from this model. The open Rust totality obligation is not claimed here.
