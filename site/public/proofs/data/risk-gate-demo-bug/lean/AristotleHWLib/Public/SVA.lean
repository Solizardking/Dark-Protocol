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
public import AristotleHWLib.Public.Trace
public import Init.Data.Ord

@[expose] public section

/-!
# Concurrent SystemVerilog Assertion semantics

This file defines the meaning of the supported SVA constructs. It follows the
behavior described by IEEE 1800-2017 while representing time as numbered
global steps. A clock is a condition on two consecutive steps, and a clocked
sequence waits for the next tick of its clock (F.5.1). The sampled value of an
expression at a tick is its value at the step of the tick, just before the edge.

Each property reads an `AugmentedTrace`. Most steps use the underlying hardware
state. Some operations temporarily force expressions to succeed or fail so that
pending sequences, `disable iff`, negation, and covers behave correctly.
-/

namespace AristotleHWLib.SVA

/-- An inclusive range of natural numbers, used for both tick offsets and
repetition counts. An unbounded range has a finite lower bound and no upper
bound; each member is still a finite natural number. The consumer determines
whether zero or a reversed bounded range is permitted. -/
inductive NatRange where
  /-- All values between `lo` and `hi`, including both bounds. -/
  | bounded (lo hi : Nat)
  /-- All values greater than or equal to `lo`. -/
  | unbounded (lo : Nat)
  deriving Repr, DecidableEq, Inhabited, BEq, Ord

variable {State : Type} {n : Nat}

/-! ## Clocks -/

/-- A clock: whether it ticks at a step, from the states of that step and the next
step. -/
abbrev Clock (State : Type) := State → State → Bool

/-- The clock that ticks at every step, used by immediate directives without an edge event
and by `@(1)`. -/
def everyStep : Clock State :=
  fun _ _ => true

/-! ## Types -/

/-- A source execution augmented with negative-time states and temporary SVA
truth overrides. `history n` supplies step `-(n + 1)` without validity constraints.

`override t = none` reads expressions normally; `some true` forces every boolean
of the step, the clock included, to pass and `some false` forces them to fail.
Overrides affect property evaluation, never sampled values. The source may retain
hardware validity proofs or be a plain `Nat → State` function. -/
structure AugmentedTrace (Source State : Type) where
  /-- The original nonnegative execution. -/
  rtl : Source
  /-- Arbitrary negative-time states; index zero denotes step -1. -/
  history : Nat → State
  /-- Temporary forced truth values for nonnegative property-evaluation steps. -/
  override : Nat → Option Bool

namespace AugmentedTrace

variable {Source Target Other : Type}

/-- Add a supplied prehistory, starting with no truth overrides. -/
abbrev ofExecution (rtl : Source) (history : Nat → State) : AugmentedTrace Source State :=
  ⟨rtl, history, fun _ => none⟩

/-- Read sampled states using a view of the source execution. Truth overrides
are intentionally excluded from expression evaluation. -/
@[reducible]
def sample (read : Source → Nat → State) (w : AugmentedTrace Source State) : Trace State :=
  Trace.extend (read w.rtl) w.history

/-- Transform the source and historical states, preserving truth overrides. -/
abbrev map (sourceMap : Source → Target) (stateMap : State → Other)
    (w : AugmentedTrace Source State) : AugmentedTrace Target Other :=
  ⟨sourceMap w.rtl, fun t => stateMap (w.history t), w.override⟩

/-- Forget the source representation while retaining prehistory and overrides. -/
abbrev view (read : Source → Nat → State) (w : AugmentedTrace Source State) :
    AugmentedTrace (Nat → State) State :=
  w.map read id

/-- Swap forced success and failure, preserving every sampled state. -/
abbrev dual (w : AugmentedTrace Source State) : AugmentedTrace Source State :=
  { w with override := fun t => (w.override t).map (! ·) }

/-- Preserve existing overrides before `boundary`, then force failure. -/
abbrev bottomAt (w : AugmentedTrace Source State) (boundary : Nat) :
    AugmentedTrace Source State :=
  { w with override := fun t => if t < boundary then w.override t else some false }

/-- Preserve existing overrides through `last`, then force success. -/
abbrev upTo (w : AugmentedTrace Source State) (last : Nat) : AugmentedTrace Source State :=
  { w with override := fun t => if t ≤ last then w.override t else some true }

end AugmentedTrace

/-- An augmented execution retaining its original source type and validity proofs.
The source only needs a coercion to `Nat → State`; SVA does not depend on any
hardware representation. Top-level assertions and covers initialize their own
overrides, so quantifying over this type never grants control of their outcome. -/
abbrev TraceOf (Execution : Type) [CoeFun Execution (fun _ => Nat → State)] :=
  AugmentedTrace Execution State

namespace TraceOf

variable {Execution : Type} [CoeFun Execution (fun _ => Nat → State)]

export AugmentedTrace (ofExecution)

/-- The full sampled-state trace consumed by SVA expressions and top-level
predicates. Temporary truth overrides do not affect sampled states. -/
@[reducible]
def toTrace (trace : TraceOf Execution) : Trace State :=
  trace.sample (fun rtl t => rtl t)

instance : CoeFun (TraceOf Execution) fun _ => Int → State where
  coe := toTrace

end TraceOf

/-- An `n`-bit value sampled from a trace at an index. -/
abbrev BitVecAt (State : Type) (n : Nat) := Trace State → Int → BitVec n

/-- One possible match of an SVA sequence.

`sequence clock trace start stop` says that the sequence, clocked by `clock`,
matches the half-open interval `[start, stop)`: `start` and `stop` bound the
consumed steps `t` with `start ≤ t < stop`. An empty match has `stop = start`.
An atom consumes the steps before the next tick of its clock and the tick itself,
so its tick is at step `stop - 1`. A sequence may have both empty and nonempty
matches, or no matches at all.

Adjacent matches share a boundary: the next match starts where the previous one
stops. Zero copies form `[start, start)`, including at step zero.
See IEEE 1800-2017, 16.9.2.1 and F.5.2. -/
abbrev Sequence (State : Type) :=
  Clock State → AugmentedTrace (Nat → State) State → Nat → Nat → Prop

/-- An SVA property evaluated as an attempt starting at one step.

`property clock trace start` says whether the property, clocked by `clock`,
succeeds when attempted at `start`. A property may also apply `disable iff`. -/
abbrev Property (State : Type) := Clock State → AugmentedTrace (Nat → State) State → Nat → Prop

namespace AugmentedTrace

instance : CoeFun (AugmentedTrace (Nat → State) State) fun _ => Int → State where
  coe := sample id

/-- `clock` ticks at step `t` (the boolean `c`). A forced success is a tick, and a
forced failure is not. -/
def tick (w : AugmentedTrace (Nat → State) State) (clock : Clock State) (t : Nat) : Prop :=
  match w.override t with
  | none => clock (w.rtl t) (w.rtl (t + 1)) = true
  | some letter => letter = true

/-- `clock` does not tick at step `t` (the boolean `!c`). A forced success satisfies
it too, and a forced failure does not. -/
def quiet (w : AugmentedTrace (Nat → State) State) (clock : Clock State) (t : Nat) : Prop :=
  match w.override t with
  | none => clock (w.rtl t) (w.rtl (t + 1)) = false
  | some letter => letter = true

/-- The last step from 0 to `t - 1` where `clock` ticks in the execution. -/
def lastTickBefore (w : AugmentedTrace (Nat → State) State) (clock : Clock State) :
    Nat → Option Nat
  | 0 => none
  | t + 1 => if clock (w.rtl t) (w.rtl (t + 1)) then some t else w.lastTickBefore clock t

/-- The state `back` ticks of `clock` before step `t`. With fewer ticks from step 0
on, it is a state of the prehistory. -/
def sampleBack (w : AugmentedTrace (Nat → State) State) (clock : Clock State) (t : Nat) :
    Nat → State
  | 0 => w.rtl t
  | back + 1 =>
    match w.lastTickBefore clock t with
    | some u => w.sampleBack clock u back
    | none => w.history back

/-- The sampled values of `clock` at step `t`: index 0 is step `t`, and index `-k`
is the `k`-th earlier tick. -/
def tickView (w : AugmentedTrace (Nat → State) State) (clock : Clock State) (t : Nat) :
    Trace State :=
  fun k => w.sampleBack clock t (-k).toNat

/-- Evaluate `c && value` at step `t` (F.5.1). Without an override, `clock` must
tick at `t` and the sampled value must not be zero; an override gives the forced
truth value. -/
def holds (w : AugmentedTrace (Nat → State) State) (clock : Clock State)
    (value : BitVecAt State 1) (t : Nat) : Prop :=
  match w.override t with
  | none => clock (w.rtl t) (w.rtl (t + 1)) = true ∧ value (w.tickView clock t) 0 ≠ 0#1
  | some letter => letter = true

/-- View sampled states with no overrides. This initializes each top-level
assertion or cover independently of any overrides carried by its source. -/
def full (trace : Trace State) : AugmentedTrace (Nat → State) State :=
  ofExecution (fun t => trace t) (fun t => trace (Int.negSucc t))

/-- Read normally before `boundary`, then force success. -/
def cutAt (boundary : Nat) (trace : Trace State) : AugmentedTrace (Nat → State) State :=
  { full trace with override := fun t => if t < boundary then none else some true }

end AugmentedTrace

/-! ## Sampled values

These functions evaluate bit-vector expressions on the sampled values of the clock
in scope. Operations such as `past` may inspect earlier ticks, and before step 0
they read the prehistory. The supplied prehistory is shared by all expressions, so
constants and repeated reads retain their meaning. Values have two states, so the
`===` and `!==` of IEEE 1800-2017 F.3.4.4 are `==` and `!=` here. -/

def ofExpr (expr : State → BitVec n) : BitVecAt State n :=
  fun trace t => expr (trace t)

/-- Count the set bits used by `onehot` and `onehot0`. -/
def countOnes (bits : BitVec n) : Nat :=
  bits.cpop.toNat

def onehot (value : BitVecAt State n) : BitVecAt State 1 :=
  fun trace t => BitVec.ofBool (countOnes (value trace t) == 1)

def onehot0 (value : BitVecAt State n) : BitVecAt State 1 :=
  fun trace t => BitVec.ofBool (countOnes (value trace t) ≤ 1)

/-- Evaluate the operand `ticks` ticks of the clock earlier, including at negative
time. The operand is evaluated normally in the supplied historical state; in
particular, a constant remains constant and nested sampling composes across step zero. -/
def past (value : BitVecAt State n) (ticks : Nat) : BitVecAt State n :=
  fun trace t => value trace (t - (ticks : Int))

/-- `$stable` (IEEE 1800-2017 F.3.4.4). -/
def stable (value : BitVecAt State n) : BitVecAt State 1 :=
  fun trace t => BitVec.stable (past value 1 trace t) (value trace t)

/-- `$changed` (IEEE 1800-2017 F.3.4.4). -/
def changed (value : BitVecAt State n) : BitVecAt State 1 :=
  fun trace t => BitVec.changed (past value 1 trace t) (value trace t)

/-- `$rose` (IEEE 1800-2017 F.3.4.4) of the operand's LSB `value`. -/
def rose (value : BitVecAt State 1) : BitVecAt State 1 :=
  fun trace t => BitVec.rose (past value 1 trace t) (value trace t)

/-- `$fell` (IEEE 1800-2017 F.3.4.4) of the operand's LSB `value`. -/
def fell (value : BitVecAt State 1) : BitVecAt State 1 :=
  fun trace t => BitVec.fell (past value 1 trace t) (value trace t)

namespace Sequence

/-! ## Sequences

A sequence matches a finite interval of steps. An atom waits for the next tick of
its clock and matches there, and `padding` counts ticks; the other operations pass
the clock to their operands. Adjacent intervals compose with `append`; overlapping
one tick uses `fusion`. Keeping these operations separate is essential: an empty
match is an identity for `append`, but cannot participate in `fusion`. -/

/-- Consume no steps. This is the empty word ε in IEEE 1800-2017 F.5.2. -/
def empty : Sequence State :=
  fun _ _ start stop => stop = start

/-- `!c[*0:$] ##1 c && value` (F.5.1.1): the steps before the tick at `stop - 1`
are quiet. -/
def atom (value : BitVecAt State 1) : Sequence State :=
  fun clock w start stop =>
    start < stop ∧ (∀ t, start ≤ t → t + 1 < stop → w.quiet clock t) ∧
      w.holds clock value (stop - 1)

def trueAtom : Sequence State :=
  atom fun _ _ => 1#1

/-- Match adjacent intervals: the right operand begins where the left stops.
This is `##1`, including when either or both operands match the empty word. -/
def append (lhs rhs : Sequence State) : Sequence State :=
  fun clock w start stop => ∃ mid, lhs clock w start mid ∧ rhs clock w mid stop

/-- Share the last tick of the left match with the first tick of the right.
This is `##0`. Both matches must consume at least one tick (16.9.2.1). -/
def fusion (lhs rhs : Sequence State) : Sequence State :=
  fun clock w start stop =>
    ∃ mid, start < mid ∧ mid ≤ stop ∧ lhs clock w start mid ∧ rhs clock w (mid - 1) stop

/-- Consume exactly `count` ticks of the clock, each after its quiet steps:
`1[*count]` under F.5.1.1. Each tick still respects truth overrides, so padding
cannot cross the end of a completed cover. -/
def padding : Nat → Sequence State
  | 0 => empty
  | count + 1 => append trueAtom (padding count)

/-- A fixed SVA delay. Zero delay shares a tick and excludes empty operands;
one uses adjacent matches (IEEE 1800-2017 F.5.2). Greater delays insert
`delay - 1` ticks between adjacent matches (F.3.4.2.2). -/
def concatExact (lhs : Sequence State) : Nat → Sequence State → Sequence State
  | 0, rhs => fusion lhs rhs
  | 1, rhs => append lhs rhs
  | delay + 2, rhs => append lhs (append (padding (delay + 1)) rhs)

/-- Choose an inclusive delay and concatenate the two matches. -/
def concat (lhs : Sequence State) (lo hi : Nat) (rhs : Sequence State) : Sequence State :=
  fun clock w start stop =>
    ∃ delay, lo ≤ delay ∧ delay ≤ hi ∧ concatExact lhs delay rhs clock w start stop

/-- Match `lhs`, wait at least `lo` ticks, and then match `rhs`. Each successful
match still ends at a finite step, but there is no maximum delay. -/
def concatUnbounded (lhs : Sequence State) (lo : Nat) (rhs : Sequence State) :
    Sequence State :=
  fun clock w start stop =>
    ∃ delay, lo ≤ delay ∧ concatExact lhs delay rhs clock w start stop

/-- Sequence conjunction. Both operands start together and the combined match
stops when the later operand stops. An empty operand leaves the other match's
boundary unchanged. Requiring equal boundaries would be SVA `intersect`. -/
def «and» (lhs rhs : Sequence State) : Sequence State :=
  fun clock w start stop =>
    ∃ lhsStop rhsStop,
      lhs clock w start lhsStop ∧ rhs clock w start rhsStop ∧ stop = max lhsStop rhsStop

/-- Sequence disjunction preserves every stopping boundary of either branch,
including empty matches. -/
def «or» (lhs rhs : Sequence State) : Sequence State :=
  fun clock w start stop => lhs clock w start stop ∨ rhs clock w start stop

/-- Match exactly `count` adjacent copies. Zero copies form the empty word;
positive copies retain every empty or nonempty alternative of the body. -/
def repeatExact (seq : Sequence State) : Nat → Sequence State
  | 0 => empty
  | 1 => seq
  | count + 2 => concat seq 1 1 (repeatExact seq (count + 1))

/-- Match a finite number of consecutive copies in the inclusive count range.
See IEEE Std 1800-2017, 16.9.2 and F.3.4.2.1; F.5.2 defines `R[*1:$]`
as a finite concatenation of one or more matches of `R`.

Each copy starts at the previous copy's stop boundary.
An unbounded upper bound allows any finite count at least the lower bound.

Zero copies consume no steps, independently of the body's truth value or clock. -/
def repeatConsecutive (seq : Sequence State) : NatRange → Sequence State
  | .bounded lo hi => fun clock w start stop =>
    ∃ count, lo ≤ count ∧ count ≤ hi ∧ repeatExact seq count clock w start stop
  | .unbounded lo => fun clock w start stop =>
    ∃ count, lo ≤ count ∧ repeatExact seq count clock w start stop

/-- Goto repetition `b[->counts]` is `(!b[*0:$] ##1 b)[*counts]` (IEEE 1800-2017
F.3.4.2.3). Each copy stops at the next tick where `value` holds. -/
def repeatGoto (value : BitVecAt State 1) (counts : NatRange) : Sequence State :=
  repeatConsecutive
    (append (repeatConsecutive (atom fun trace t => ~~~value trace t) (.unbounded 0)) (atom value))
    counts

/-- Nonconsecutive repetition `b[=counts]` is `b[->counts] ##1 !b[*0:$]` (F.3.4.2.3):
the match can continue through later ticks where `value` fails. Zero copies match
`!b[*0:$]`, including the empty word. -/
def repeatNonconsecutive (value : BitVecAt State 1) (counts : NatRange) : Sequence State :=
  append (repeatGoto value counts)
    (repeatConsecutive (atom fun trace t => ~~~value trace t) (.unbounded 0))

/-- Wait between `lo` and `hi` ticks of the clock from `start`, then match `seq`:
`##[lo:hi] seq` is `1[*lo:hi] ##1 seq` (F.3.4.2.2). The waiting period includes
the starting step. -/
def leadingDelay (lo hi : Nat) (seq : Sequence State) : Sequence State :=
  fun clock w start stop =>
    ∃ delay mid, lo ≤ delay ∧ delay ≤ hi ∧
      padding delay clock w start mid ∧ seq clock w mid stop

end Sequence

/-- `t` is the tick of `clock` with `count` earlier ticks from `start` on. -/
def NthTick (clock : Clock State) (w : AugmentedTrace (Nat → State) State) (start : Nat) :
    Nat → Nat → Prop
  | 0, t => Sequence.trueAtom clock w start (t + 1)
  | count + 1, t =>
    ∃ k, Sequence.trueAtom clock w start (k + 1) ∧ NthTick clock w (k + 1) count t

namespace Property

open Sequence

/-! ## Properties

An assertion or assumption accepts a bare or `weak` sequence that still waits
for future ticks. A cover requires a completed match. Negation and implication
use trace overrides to preserve those rules when they reverse or combine
conditions. -/

/-- Require a completed nonempty match: `strong(s)`, or a bare sequence in a
cover. Empty matches never witness a sequential property (16.12.2 and F.5.3.1).
Section 16.12.22 separately restricts which sequences may be used as properties. -/
def strong (seq : Sequence State) : Property State :=
  fun clock w start => ∃ stop, seq clock w start stop ∧ start < stop

/-- Accept a sequence while it can still complete a nonempty match in the
future: `weak(s)`, or a bare sequence in an assertion or assumption. -/
def weak (seq : Sequence State) : Property State :=
  fun clock w start => ∀ last, start ≤ last →
    ∃ stop, seq clock (w.upTo last) start stop ∧ start < stop

def «not» (property : Property State) : Property State :=
  fun clock w start => ¬ property clock w.dual start

def «and» (lhs rhs : Property State) : Property State :=
  fun clock w start => lhs clock w start ∧ rhs clock w start

def «or» (lhs rhs : Property State) : Property State :=
  fun clock w start => lhs clock w start ∨ rhs clock w start

def implies (lhs rhs : Property State) : Property State :=
  fun clock w start => lhs clock w.dual start → rhs clock w start

def iff (lhs rhs : Property State) : Property State :=
  «and» (implies lhs rhs) (implies rhs lhs)

/-- Each nonempty antecedent match starts the consequent on its last consumed
step. Empty matches create no overlapped implication obligation (F.5.3). -/
def overlappedImplication (lhs : Sequence State) (rhs : Property State) : Property State :=
  fun clock w start => ∀ stop, lhs clock w.dual start stop → start < stop → rhs clock w (stop - 1)

/-- Conditional property (IEEE 1800-2017 F.3.4.3.4). -/
def conditional (condition : BitVecAt State 1) (ifTrue : Property State)
    (ifFalse : Option (Property State)) : Property State :=
  match ifFalse with
  | none => overlappedImplication (atom condition) ifTrue
  | some ifFalse =>
    «and» (overlappedImplication (atom condition) ifTrue)
      («or» (weak (atom condition)) ifFalse)

/-- Property `case` (IEEE 1800-2017 F.3.4.3.5). An item matches when one of its
expressions equals `selector`; the caller extends the operands first (12.5). -/
def case (selector : BitVecAt State n)
    (items : List (List (BitVecAt State n) × Property State))
    (default : Option (Property State)) : Property State :=
  let branch := items.foldr (init := default) fun (expressions, property) ifFalse =>
    let selected : BitVecAt State 1 := fun trace t =>
      .ofBool (expressions.any (· trace t == selector trace t))
    some (conditional selected property ifFalse)
  match branch with
  | some property => property
  -- Only an empty case without a default reaches here: nothing can fail.
  | none => fun _ _ _ => True

/-- Appending one step (`trueAtom everyStep`) also turns an empty antecedent into
an obligation at `start`, as required by 16.12.7. Nonempty matches trigger at their
stop boundary. -/
def nonOverlappedImplication (lhs : Sequence State) (rhs : Property State) : Property State :=
  overlappedImplication (concat lhs 1 1 fun _ => trueAtom everyStep) rhs

def sEventually (property : Property State) : Property State :=
  fun clock w start => ∃ count t, NthTick clock w start count t ∧ property clock w t

/-- Strong eventuality in the inclusive interval `[lo:hi]`, measured in ticks of
the clock from the first tick of this attempt (IEEE 1800-2017 §16.12). -/
def sEventuallyWithin (lo hi : Nat) (property : Property State) : Property State :=
  fun clock w start =>
    ∃ count t, lo ≤ count ∧ count ≤ hi ∧ NthTick clock w start count t ∧ property clock w t

/-- Strong eventuality in `[lo:$]`: the response must occur at least `lo` ticks of
the clock after the first tick of this attempt. -/
def sEventuallyFrom (lo : Nat) (property : Property State) : Property State :=
  fun clock w start => ∃ count t, lo ≤ count ∧ NthTick clock w start count t ∧ property clock w t

/-- `always p` is `p until 0` (F.3.4.3.8), and F.5.1.2 reads the clock of `until`
through `not`. So the ticks come from the dual trace: `p` must also hold at a
forced failure, and no obligation follows a forced success. -/
def always (property : Property State) : Property State :=
  fun clock w start => ∀ count t, NthTick clock w.dual start count t → property clock w t

/-- Always in the inclusive interval `[lo:hi]`, measured in ticks of the clock
from the first tick of this attempt (IEEE 1800-2017 §16.12.11). -/
def alwaysWithin (lo hi : Nat) (property : Property State) : Property State :=
  fun clock w start =>
    ∀ count t, lo ≤ count → count ≤ hi → NthTick clock w.dual start count t → property clock w t

/-- Always in `[lo:$]`: at every tick at least `lo` ticks of the clock after the
first tick of this attempt. -/
def alwaysFrom (lo : Nat) (property : Property State) : Property State :=
  fun clock w start =>
    ∀ count t, lo ≤ count → NthTick clock w.dual start count t → property clock w t

/-- `nexttime [count] p` (IEEE 1800-2017 §16.12.10): `p` holds at the tick `count` ticks of the
clock after the first tick of this attempt, if that tick exists. Bare `nexttime p` has
`count = 1`. F.5.1.2 reaches each tick through `!c until c`, which fails at a forced failure.
Here the ticks come from the dual trace, as in `always`, so a forced failure is a tick where `p`
must hold. This agrees with F.5.1.2 because every supported property fails from a forced
failure. -/
def nexttime (count : Nat) (property : Property State) : Property State :=
  fun clock w start => ∀ t, NthTick clock w.dual start count t → property clock w t

/-- `s_nexttime [count] p` (IEEE 1800-2017 §16.12.10): the tick of `nexttime` exists and `p`
holds there. -/
def sNexttime (count : Nat) (property : Property State) : Property State :=
  fun clock w start => ∃ t, NthTick clock w start count t ∧ property clock w t

/-- `lhs until rhs` (F.5.3.1): `rhs` holds at a tick and `lhs` at every earlier tick, or
`lhs` holds at every tick. F.5.1.2 reads the tick of `rhs` directly and the ticks of
`lhs` through `not`, as in `always`. -/
def «until» (lhs rhs : Property State) : Property State :=
  fun clock w start =>
    (∃ count t, NthTick clock w start count t ∧ rhs clock w t ∧
      ∀ before u, NthTick clock w.dual start before u → u < t → lhs clock w u) ∨
    always lhs clock w start

/-- `lhs s_until rhs` (F.3.4.3.8). -/
def sUntil (lhs rhs : Property State) : Property State :=
  «and» («until» lhs rhs) (sEventually rhs)

/-- `lhs until_with rhs` (F.3.4.3.8). -/
def untilWith (lhs rhs : Property State) : Property State :=
  «until» lhs («and» lhs rhs)

/-- `lhs s_until_with rhs` (F.3.4.3.8). -/
def sUntilWith (lhs rhs : Property State) : Property State :=
  sUntil lhs («and» lhs rhs)

open AugmentedTrace

/-! ## Disabling properties

`disable iff` watches its condition throughout a property attempt. The condition
reads every step, not only the ticks: no clock flows into it (F.5.1.2). -/

/-- `firstDisableAt disabled trace start i` says that `i` is the first step at
or after `start` where `disabled` is true. -/
def firstDisableAt (disabled : BitVecAt State 1) (trace : Trace State) (start i : Nat) : Prop :=
  start ≤ i ∧ disabled trace i ≠ 0 ∧ ∀ j, start ≤ j → j < i → disabled trace j = 0

/-- Apply `disable iff` to an assertion or assumption. An attempt succeeds if
the property succeeds or the disabling condition becomes true. -/
def disableIff (disabled : BitVecAt State 1) (property : Property State) :
    Property State :=
  fun clock w start =>
    ((∀ i, start ≤ i → disabled (w.sample id) i = 0) ∧
      property clock (full (w.sample id)) start)
    ∨ ∃ i, firstDisableAt disabled (w.sample id) start i ∧
      property clock (cutAt i (w.sample id)) start

/-- Apply `disable iff` to a cover. A disabled attempt does not count as a cover
hit, so the property must complete before the disabling condition becomes true. -/
def disableIffPass (disabled : BitVecAt State 1) (property : Property State) :
    Property State :=
  fun clock w start =>
    ((∀ i, start ≤ i → disabled (w.sample id) i = 0) ∧ property clock w start)
    ∨ ∃ i, firstDisableAt disabled (w.sample id) start i ∧
      property clock (w.bottomAt i) start

/-- Require the property to succeed when started at every tick of `clock`. Each
attempt starts with no overrides, even if the supplied sampled trace came from an
augmentation carrying overrides. -/
def HoldsOn (clock : Clock State) (property : Property State) (trace : Trace State) : Prop :=
  ∀ start, (AugmentedTrace.full trace).tick clock start →
    property clock (AugmentedTrace.full trace) start

/-- Require at least one completed property attempt at a tick of `clock`. A
property that is merely waiting for future ticks does not count as a cover hit.
Initialize overrides here before applying the cover cutoff; source overrides
cannot create a hit. -/
def CoveredOn (clock : Clock State) (property : Property State) (trace : Trace State) : Prop :=
  ∃ start cut, (AugmentedTrace.full trace).tick clock start ∧ start < cut ∧
    property clock ((AugmentedTrace.full trace).bottomAt cut) start

/-- Require the single attempt started at the first tick of `clock` to succeed.
A concurrent assertion or assumption in an `initial` procedure has this meaning.
The attempt starts with no overrides, as in `HoldsOn`. It holds when `clock`
never ticks. -/
def HoldsInitially (clock : Clock State) (property : Property State) (trace : Trace State) :
    Prop :=
  ∀ start, NthTick clock (AugmentedTrace.full trace) 0 0 start →
    property clock (AugmentedTrace.full trace) start

/-- Require the single attempt started at the first tick of `clock` to complete.
A concurrent cover in an `initial` procedure has this meaning. As in `CoveredOn`,
a property that is merely waiting for future ticks does not count as a hit. -/
def CoveredInitially (clock : Clock State) (property : Property State) (trace : Trace State) :
    Prop :=
  ∃ start cut, NthTick clock (AugmentedTrace.full trace) 0 0 start ∧ start < cut ∧
    property clock ((AugmentedTrace.full trace).bottomAt cut) start

end Property

end AristotleHWLib.SVA
