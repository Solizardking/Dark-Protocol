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

/-!
# Clocks

`RisesInfinitelyOften`, `FlipsEvery` and `RisesOnlyOn` state clock assumptions. The finite
rising-edge queries and relations need no fairness. The generated model states no clock
assumption, so a proof takes each one that it needs as an ordinary hypothesis.
-/

namespace AristotleHWLib

/-- `c` has a rising edge at or after every step. -/
def RisesInfinitelyOften (c : Nat → BitVec 1) : Prop :=
  ∀ t, ∃ t', t ≤ t' ∧ posedge (c t') (c (t' + 1)) = true

/-- `c` flips exactly on the steps `t` with `t % n = phase`, for one `phase < n`.
This fixes a period of `2 * n` steps, a 50% duty cycle and no jitter. The initial
value and phase are unconstrained. -/
def FlipsEvery (n : Nat) (c : Nat → BitVec 1) : Prop :=
  ∃ phase < n, ∀ t, c (t + 1) ≠ c t ↔ t % n = phase

/-- Every rising edge of `c` coincides with a rising edge of `base`. -/
def RisesOnlyOn (c base : Nat → BitVec 1) : Prop :=
  ∀ t, posedge (c t) (c (t + 1)) = true → posedge (base t) (base (t + 1)) = true

/-- Rising-edge indices in `[start, stop)`, in increasing order. Index `t` denotes the
transition from `c t` to `c (t + 1)`. The list is empty when `stop ≤ start`. -/
def risingEdges (c : Nat → BitVec 1) (start stop : Nat) : List Nat :=
  (List.range' start (stop - start)).filter fun t => posedge (c t) (c (t + 1))

/-- Number of rising edges in `[start, stop)`. -/
def risingEdgeCount (c : Nat → BitVec 1) (start stop : Nat) : Nat :=
  (risingEdges c start stop).length

/-- Last rising-edge index strictly before `before`, or `none` if there is no such edge.
This also applies to clocks that never rise or have stopped. -/
def lastRisingEdge? (c : Nat → BitVec 1) (before : Nat) : Option Nat :=
  (risingEdges c 0 before).getLast?

/-- `u` is the `n`th rising edge after the rising edge at `t`, counting edges in `(t, u]`.
Both endpoints must be rising edges; `n = 0` means `u = t`. -/
def NthNextRisingEdge (c : Nat → BitVec 1) (t n u : Nat) : Prop :=
  posedge (c t) (c (t + 1)) = true ∧ posedge (c u) (c (u + 1)) = true ∧ t ≤ u ∧
    risingEdgeCount c (t + 1) (u + 1) = n

/-- `t` and `u` are consecutive rising edges, with `t < u`. -/
def NextRisingEdge (c : Nat → BitVec 1) (t u : Nat) : Prop :=
  NthNextRisingEdge c t 1 u

end AristotleHWLib
