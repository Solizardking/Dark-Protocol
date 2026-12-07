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

@[expose] public section

/-!
# Bit-vector operations

Generic `BitVec` operations used by module interfaces and SVA formulas. It also defines
the edge tests `posedge` and `negedge`.
-/

namespace BitVec

variable {w : Nat}

/-- Helper function that computes reduction XOR as a Bool. -/
def foldXorBool (b : BitVec w) : Bool :=
  Fin.foldl w (fun acc i ↦ acc ^^ b[i.val]) false

/-- Reduction XOR operation corresponding to `^_` in Verilog. -/
def foldXor (b : BitVec w) : BitVec 1 :=
  BitVec.ofBool (foldXorBool b)

/-- Reduction XNOR operation corresponding to `~^_` or `^~_` in Verilog. -/
def foldNXor (b : BitVec w) : BitVec 1 :=
  ~~~(foldXor b)

/-- Update `len` bits of `x` starting at `start` with the bits of `y`. -/
def updateSubrange' {w : Nat} (x : BitVec w) (start len : Nat) (y : BitVec len) : BitVec w :=
  let mask := ~~~(((allOnes len).zeroExtend w) <<< start)
  let y' := ((y.zeroExtend w) <<< start)
  (mask &&& x) ||| y'

/-- Update the inclusive bit range from `lo` through `hi`. -/
def updateSubrange (x : BitVec w) (hi lo : Nat) (y : BitVec (hi - lo + 1)) : BitVec w :=
  x.updateSubrange' lo _ y

/-- Set a bit when its index is in bounds. -/
def setIfInBounds (xs : BitVec w) (i : Nat) (x : Bool) : BitVec w := by
  refine if H : xs[i]? = !x then .ofNatLT (xs.toNat ^^^ (1 <<< i)) ?_ else xs
  apply Nat.xor_lt_two_pow xs.isLt
  rw [Nat.shiftLeft_eq, Nat.one_mul]
  refine Nat.pow_lt_pow_right ?_ (BitVec.getElem?_eq_some_iff.mp H).1
  decide

/-- Word-level selected value used by `pmux`. -/
def pmuxSelected {w n : Nat} (sel : BitVec n) :
    (idx : Nat) → List (BitVec w) → BitVec w
  | _, [] => 0#w
  | idx, c :: cs =>
      ((BitVec.ofBool (sel.getLsbD idx)).signExtend w &&& c) |||
        pmuxSelected sel (idx + 1) cs

/-- Selector mask for the cases present in a `pmux`. -/
def pmuxCaseMask {w n : Nat} :
    (idx : Nat) → List (BitVec w) → BitVec n
  | _, [] => 0#n
  | idx, _ :: cs =>
      BitVec.ofNat n (2 ^ idx) ||| pmuxCaseMask (idx + 1) cs

/-- Whether at most one bit of `sel` is set, as in SystemVerilog `$onehot0`. -/
def isOneHot0 {n : Nat} (sel : BitVec n) : Bool :=
  (sel &&& (sel - 1#n)) == 0#n

/-- Whether exactly one bit of `sel` is set, as in SystemVerilog `$onehot`. -/
def isOneHot {n : Nat} (sel : BitVec n) : Bool :=
  sel.cpop.toNat == 1

/-- Whether the current sample equals the previous sample (`$stable`). -/
def stable {n : Nat} (previous current : BitVec n) : BitVec 1 :=
  BitVec.ofBool (previous == current)

/-- Whether the current sample differs from the previous sample (`$changed`). -/
def changed {n : Nat} (previous current : BitVec n) : BitVec 1 :=
  BitVec.ofBool (previous != current)

/-- Whether the operand's LSB changed to one (`$rose`). -/
def rose {n : Nat} (previous current : BitVec n) : BitVec 1 :=
  BitVec.ofBool (previous.extractLsb' 0 1 != 1#1 && current.extractLsb' 0 1 == 1#1)

/-- Whether the operand's LSB changed to zero (`$fell`). -/
def fell {n : Nat} (previous current : BitVec n) : BitVec 1 :=
  BitVec.ofBool (previous.extractLsb' 0 1 != 0#1 && current.extractLsb' 0 1 == 0#1)

/-- Parallel multiplexer: `cases[i]` when bit `i` is the only set bit of `sel` and
`i < cases.length`, otherwise `default`. -/
def pmux {w n : Nat} (sel : BitVec n) (default : BitVec w)
    (cases : List (BitVec w)) : BitVec w :=
  let selectedMask := pmuxCaseMask (w := w) (n := n) 0 cases
  let hasSelectedCase := sel != 0#n && (sel &&& ~~~selectedMask) == 0#n
  bif hasSelectedCase && sel.isOneHot0 then pmuxSelected sel 0 cases else default

/-- Shift by a signed amount: a logical right shift by `right` when `right` is
nonnegative, and a left shift by `-right` otherwise. -/
def shift {w n : Nat} (left : BitVec w) (right : BitVec n) : BitVec w :=
  bif right.slt 0 then left <<< (-right) else left >>> right

/-- Bitwise multiplexer: each bit comes from `ifTrue` where `sel` is set and from
`ifFalse` elsewhere. -/
def bwmux {w : Nat} (sel ifTrue ifFalse : BitVec w) : BitVec w :=
  (sel &&& ifTrue) ||| (~~~sel &&& ifFalse)

/-- Worker that scans binary-multiplexer cases from `idx`. -/
def bmuxAt (width idx : Nat) {n : Nat} (sel : BitVec n) :
    List (BitVec width) → BitVec width → BitVec width
  | [], dflt => dflt
  | c :: cs, dflt =>
      bif sel == BitVec.ofNat n idx then c else bmuxAt width (idx + 1) sel cs dflt

/-- Binary multiplexer: the entry of `cases` at index `sel`, or `dflt` if there is
none. -/
def bmux (width : Nat) {n : Nat} (sel : BitVec n) (cases : List (BitVec width))
    (dflt : BitVec width) : BitVec width :=
  bmuxAt width 0 sel cases dflt

/-- Demultiplexer: `2 ^ n` blocks of width `w`, with `data` in block `sel` and zeros
elsewhere. -/
def demux {w n : Nat} (sel : BitVec n) (data : BitVec w) : BitVec (2 ^ n * w) :=
  (data.zeroExtend (2 ^ n * w)) <<< (sel.toNat * w)

/-- Variable-offset part select with a signed offset: the `width` bits of `base`
starting at bit `offset`, reading zero outside `base`. -/
def signedExtractLsb' {w n : Nat} (base : BitVec w) (offset : BitVec n) (width : Nat) :
    BitVec width :=
  bif offset.msb then (base.setWidth width) <<< ((-offset).toNat)
  else extractLsb' offset.toNat width base

/-- Select a variable window, using the corresponding fallback bit wherever the
window lies outside the base. Interpret the offset as signed when `signed` is true.
The result is deterministic for a given fallback; callers supply unknown choices. -/
def partSelectWithDefault {w n m : Nat} (base : BitVec w) (offset : BitVec n)
    (fallback : BitVec m) (signed : Bool) : BitVec m :=
  let select := fun value =>
    bif signed then signedExtractLsb' value offset m else extractLsb' offset.toNat m value
  bwmux (select (allOnes w)) (select base) fallback

end BitVec

namespace AristotleHWLib

/-- Whether a one-bit signal rises from `old` to `new`. -/
def posedge (old new : BitVec 1) : Bool :=
  old == 0#1 && new == 1#1

/-- Whether a one-bit signal falls from `old` to `new`. -/
def negedge (old new : BitVec 1) : Bool :=
  old == 1#1 && new == 0#1

end AristotleHWLib
