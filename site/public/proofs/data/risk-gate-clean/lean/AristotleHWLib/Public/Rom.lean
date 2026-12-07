/-
Copyright (c) 2026 Concordance Inc. dba Harmonic. All rights reserved.

PROPRIETARY AND CONFIDENTIAL TO CONCORDANCE INC. DBA HARMONIC

This file and its contents are confidential and proprietary to Harmonic.
It is provided to you for the sole and limited purpose of understanding the
properties specified herein. No other use is permitted.

This file is NOT licensed for, and you may not use it to, learn, derive,
replicate, reverse engineer, or implement (a) any method or technique for
specifying, encoding, or formalizing properties, (b) any translation or
modeling of hardware descriptions into Lean or any other
representation, or (c) any proof, verification, or related technique, whether
for use with any other current or future system of your own or a third party.

This is a notice of limited permitted use only. It grants no license or other
right beyond the limited purpose stated above and does not supersede any
written agreement between you and Harmonic. Any use, reproduction,
distribution, or disclosure not expressly authorized in writing by Harmonic
is prohibited.
-/

module

public import AristotleHWLib.Public.Defs

@[expose] public section

namespace BitVec

/-- Words per literal block: at most 128 words and 2048 bits, unless one word
already exceeds 2048 bits. -/
def romBlockWords (width : Nat) : Nat :=
  if width ≤ 16 then 128 else if width > 2048 then 1 else 2048 / width

/-- Decode a literal block with the first word in its low bits. -/
def decodeRomBlock (width : Nat) : Nat → Nat → List (BitVec width) → List (BitVec width)
  | 0, _, tail => tail
  | count + 1, packed, tail =>
    BitVec.ofNat width packed :: decodeRomBlock width count (packed >>> width) tail

/-- Decode address-ordered literal blocks into exactly `count` words. Each block
contains `romBlockWords width` words, except the final block may be partial.
Missing words are zero and excess bits or blocks are ignored. -/
def decodeRomList (width count : Nat) (blocks : List Nat) : List (BitVec width) :=
  match count, blocks with
  | 0, _ => []
  | count + 1, [] => List.replicate (count + 1) (BitVec.ofNat width 0)
  | count + 1, packed :: rest =>
    let blockWords := romBlockWords width
    let taken := if count + 1 < blockWords then count + 1 else blockWords
    decodeRomBlock width taken packed (decodeRomList width (count + 1 - taken) rest)
termination_by structural blocks

/-- A constant ROM: `bmux` over the `count` words decoded from `blocks`. -/
def bmuxRom (width : Nat) {n : Nat} (sel : BitVec n)
    (count : Nat) (blocks : List Nat) (dflt : BitVec width) : BitVec width :=
  bmux width sel (decodeRomList width count blocks) dflt

end BitVec
