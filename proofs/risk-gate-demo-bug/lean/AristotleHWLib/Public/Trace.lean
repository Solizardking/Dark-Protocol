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

namespace AristotleHWLib

/-- A sampled state at every integer step. Nonnegative steps describe the hardware
run; negative steps supply an arbitrary prehistory. Temporal combinators and SVA
properties attempt only nonnegative steps, but sampled expressions may read the
prehistory. This type alone imposes no hardware-validity constraints. -/
abbrev Trace (State : Type) := Int → State

namespace Trace

/-- Extend a nonnegative trace with a supplied prehistory. `history 0` is step
`-1`, `history 1` is step `-2`, and so on. This imposes no constraints on history. -/
@[reducible]
def extend {State : Type} (trace history : Nat → State) : Trace State
  | .ofNat t => trace t
  | .negSucc t => history t

end Trace

end AristotleHWLib
