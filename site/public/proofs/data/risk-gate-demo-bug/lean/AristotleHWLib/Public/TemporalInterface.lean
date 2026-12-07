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

public import AristotleHWLib.Public.Trace

@[expose] public section

/-!
# Temporal interface vocabulary

SVA-style temporal combinators for stating properties of a discrete-time
hardware trace. A `Trace Snapshot` contains a snapshot at every integer global
step, including arbitrary prehistory at negative steps. These combinators
quantify over nonnegative steps `t : Nat`; a temporal *property* is a predicate
`Nat → Prop`. The operators count steps, as if a clock ticks at every step.
Statements may explicitly read negative steps when they need prehistory.

Each module's public interface supplies its own `Snapshot`, and property files
state `Trace Snapshot → Prop` predicates in this vocabulary.

This file is the *statement* vocabulary only: it contains definitions and
notation, and no lemmas. Everything needed to write a property lives here;
nothing here needs to be unfolded to read a property.

## Main definitions

* One-bit ports: `high`, `low`, and the edge/stability predicates `rose`,
  `fell`, `stable`.
* Window quantifiers: `AlwaysFrom`, `EventuallyFrom`, `EventuallyWithin`,
  `AlwaysWithin`, `Throughout`, with the trace-oriented wrappers `AlwaysOn`,
  `AlwaysStep` and the `Until` combinator.
* Leads-to: the predicate-level `LeadsTo` (`P ↝ Q`) and its trace-oriented
  trigger/response wrappers `Responds`, `RespondsWithin`, `RespondsAfter`,
  `RespondsAfterRange`.
* Recurrence: `RecursFrom`/`Recurs` ("infinitely often from `start`").
* SVA sequences: `Atom`/`At` with the `Delay`/`DelayRange` delay algebra and the
  sequence-level `SeqLeadsTo*`.
* Event counting: the cumulative event counter `count`.
* `UnderAssumptions`, for "under a per-step invariant, `P`".

## Notation

`□[start] P` and `□ P` denote `AlwaysFrom`; `◇[start] P`, `◇ P` and `◇[start,k] P`
the eventualities; `P ↝ Q` the predicate-level leads-to; and `S ##[n] T`,
`S ##[lo:hi] T`, `|->`, `|=>` the SVA-inspired sequence composition.
-/

namespace AristotleHWLib
namespace Temporal

/-! ## One-bit port helpers

Readable predicates for the common case of one-bit interface signals. -/

/-- `high b` is the proposition that the one-bit vector `b` is `1#1`. -/
@[reducible]
def high (b : BitVec 1) : Prop :=
  b = 1#1

/-- `low b` is the proposition that the one-bit vector `b` is `0#1`. -/
@[reducible]
def low (b : BitVec 1) : Prop :=
  b = 0#1

/-- `rose sig T t` holds when `sig` rises from `low` at step `t` to `high` at
step `t + 1`; the rising edge is the transition into `t + 1`. -/
def rose {Snapshot : Type} (sig : Snapshot → BitVec 1) (T : Trace Snapshot) (t : Nat) : Prop :=
  low (sig (T t)) ∧ high (sig (T (t + 1)))

/-- `fell sig T t` holds when `sig` falls from `high` at step `t` to `low` at
step `t + 1`. -/
def fell {Snapshot : Type} (sig : Snapshot → BitVec 1) (T : Trace Snapshot) (t : Nat) : Prop :=
  high (sig (T t)) ∧ low (sig (T (t + 1)))

/-- `stable sig T t` holds when `sig` takes the same value at steps `t` and
`t + 1`. The value type is arbitrary, so it serves both control bits and wider
data. -/
def stable {Snapshot α : Type} (sig : Snapshot → α) (T : Trace Snapshot) (t : Nat) : Prop :=
  sig (T t) = sig (T (t + 1))

/-! ## Window quantifiers -/

/-- `AlwaysFrom start P`, written `□[start] P`, holds when `P t` holds for every
step `t ≥ start`. -/
def AlwaysFrom (start : Nat) (P : Nat → Prop) : Prop :=
  ∀ t, start ≤ t → P t

/-- `EventuallyFrom start P`, written `◇[start] P`, holds when `P t` holds for
some step `t ≥ start`: unbounded liveness, with no deadline. -/
def EventuallyFrom (start : Nat) (P : Nat → Prop) : Prop :=
  ∃ t, start ≤ t ∧ P t

/-- `EventuallyWithin start k P`, written `◇[start,k] P`, holds when `P t` holds
for some `t` with `start ≤ t ≤ start + k`: a bounded response within `k` steps. -/
def EventuallyWithin (start k : Nat) (P : Nat → Prop) : Prop :=
  ∃ t, start ≤ t ∧ t ≤ start + k ∧ P t

/-- `□[start] P` is `AlwaysFrom start P`: `P` holds at every step `≥ start`. -/
notation:40 "□[" start "]" P:41 => AlwaysFrom start P

/-- `□ P` is `AlwaysFrom 0 P`: `P` holds at every step. -/
notation:40 "□" P:41 => AlwaysFrom 0 P

/-- `◇[start] P` is `EventuallyFrom start P`: `P` holds at some step `≥ start`. -/
notation:40 "◇[" start "]" P:41 => EventuallyFrom start P

/-- `◇ P` is `EventuallyFrom 0 P`: `P` holds at some step. -/
notation:40 "◇" P:41 => EventuallyFrom 0 P

/-- `◇[start,k] P` is `EventuallyWithin start k P`: `P` holds at some step in
`[start, start + k]`. -/
notation:40 "◇[" start "," k "]" P:41 => EventuallyWithin start k P

/-- `AlwaysOn T P` holds when the snapshot predicate `P` holds at every nonnegative step of
trace `T`; the trace-oriented form of `□` that avoids writing `fun t ↦ P (T t)`. -/
def AlwaysOn {Snapshot : Type} (T : Trace Snapshot) (P : Snapshot → Prop) : Prop :=
  □(fun t ↦ P (T t))

/-- `AlwaysStep T P` holds when every adjacent snapshot pair `(T t, T (t + 1))`
at nonnegative steps of trace `T` satisfies `P`; use it for step-shaped specs. -/
def AlwaysStep {Snapshot : Type} (T : Trace Snapshot) (P : Snapshot → Snapshot → Prop) : Prop :=
  □(fun t ↦ P (T t) (T (t + 1)))

/-! ### Bounded universal windows -/

/-- `AlwaysWithin start k P` holds when `P` holds at every step in the inclusive
window `[start, start + k]`. -/
def AlwaysWithin (start k : Nat) (P : Nat → Prop) : Prop :=
  ∀ t, start ≤ t → t ≤ start + k → P t

/-- `Throughout start stop P` holds when `P` holds at every step in the inclusive
interval `[start, stop]`. -/
def Throughout (start stop : Nat) (P : Nat → Prop) : Prop :=
  ∀ t, start ≤ t → t ≤ stop → P t

/-! ## Until -/

/-- `Until start P Q` holds when `Q` holds at some step `≥ start` and `P` holds
at every step strictly before it: SVA `P U Q` semantics. -/
def Until (start : Nat) (P Q : Nat → Prop) : Prop :=
  ∃ k, Q (start + k) ∧ ∀ j, j < k → P (start + j)

/-! ## Recurrence

`RecursFrom start P` ("`P` recurs from `start`", i.e. holds infinitely often from
`start`) is the central liveness shape for fairness assumptions: from every step
`≥ start`, `P` holds again at some later step. -/

/-- `RecursFrom start P` holds when, from every step `≥ start`, `P` holds at some
later or equal step. -/
def RecursFrom (start : Nat) (P : Nat → Prop) : Prop :=
  ∀ n, start ≤ n → ◇[n]P

/-- `Recurs P` is `RecursFrom 0 P`: `P` holds infinitely often. -/
def Recurs (P : Nat → Prop) : Prop :=
  RecursFrom 0 P

/-! ## Leads-to

`P ↝ Q` ("`P` leads to `Q`") is the predicate-level liveness primitive: from any
step where `P` holds, `Q` holds at some later or equal step. -/

/-- `LeadsTo P Q`, written `P ↝ Q`, holds when every step satisfying `P` is
followed by a step (at or after it) satisfying `Q`. -/
def LeadsTo (P Q : Nat → Prop) : Prop :=
  ∀ n, P n → ◇[n]Q

@[inherit_doc]
scoped infix:50 " ↝ " => LeadsTo

/-! ## SVA-style sequence delays -/

/-- A temporal sequence: `S start stop` holds when `S` matches over the step
interval `[start, stop]`. Intentionally minimal, but enough to model SVA sequence
composition through the `##` delays below. -/
abbrev Seq :=
  Nat → Nat → Prop

/-- `Atom P` is the one-step sequence that matches exactly at `start` when
`P start` holds. -/
def Atom (P : Nat → Prop) : Seq := fun start stop ↦ stop = start ∧ P start

/-- `At T P` lifts a snapshot predicate into a one-step sequence over trace
`T`. It is the trace-oriented form of `Atom fun t ↦ P (T t)`. -/
def At {Snapshot : Type} (T : Trace Snapshot) (P : Snapshot → Prop) : Seq :=
  Atom fun t ↦ P (T t)

/-- Fixed-delay sequence composition. `Delay n S T` is the SVA-style
`S ##n T`: `S` matches from `start` to some `mid`, then `T` matches starting
`n` steps after `mid`. -/
def Delay (n : Nat) (S T : Seq) : Seq := fun start stop ↦ ∃ mid, S start mid ∧ T (mid + n) stop

/-- Ranged-delay sequence composition. `DelayRange lo hi S T` is the
SVA-style `S ##[lo:hi] T`. -/
def DelayRange (lo hi : Nat) (S T : Seq) : Seq := fun start stop ↦
  ∃ mid d, S start mid ∧ lo ≤ d ∧ d ≤ hi ∧ T (mid + d) stop

/-- `EventuallySeqFrom start S` holds when `S` has a match whose start step is
at or after `start`. -/
def EventuallySeqFrom (start : Nat) (S : Seq) : Prop :=
  ∃ t stop, start ≤ t ∧ S t stop

/-- `EventuallySeqWithin start k S` holds when `S` has a match whose start step
lies in `[start, start + k]`. -/
def EventuallySeqWithin (start k : Nat) (S : Seq) : Prop :=
  ∃ t stop, start ≤ t ∧ t ≤ start + k ∧ S t stop

/-- `SeqLeadsTo antecedent consequent` holds when every match of `antecedent` is
followed immediately by some match of `consequent` from the antecedent's ending
step. -/
def SeqLeadsTo (antecedent consequent : Seq) : Prop :=
  ∀ start stop, antecedent start stop → ∃ stop', consequent stop stop'

/-- `SeqLeadsToWithin antecedent consequent k` holds when every match of
`antecedent` is followed by some match of `consequent` starting within `k` steps
of the antecedent's ending step. -/
def SeqLeadsToWithin (antecedent consequent : Seq) (k : Nat) : Prop :=
  ∀ start stop, antecedent start stop → ∃ delay stop', delay ≤ k ∧ consequent (stop + delay) stop'

/-- `SeqLeadsToAfter antecedent consequent n` holds when every match of
`antecedent` is followed by some match of `consequent` starting exactly `n` steps
after the antecedent's ending step. -/
def SeqLeadsToAfter (antecedent consequent : Seq) (n : Nat) : Prop :=
  ∀ start stop, antecedent start stop → ∃ stop', consequent (stop + n) stop'

/-- `SeqLeadsToAfterRange antecedent consequent lo hi` holds when every match of
`antecedent` is followed by some match of `consequent` starting after a delay in
`[lo, hi]` from the antecedent's ending step. -/
def SeqLeadsToAfterRange (antecedent consequent : Seq) (lo hi : Nat) : Prop :=
  ∀ start stop,
    antecedent start stop → ∃ delay stop', lo ≤ delay ∧ delay ≤ hi ∧ consequent (stop + delay) stop'

/-! ## SVA-inspired sequence notation -/

/-- SVA-inspired fixed-delay notation for `Delay`.

Semantic note: this uses bracketed Lean syntax `S ##[n] T` instead of SVA's
unbracketed `S ##n T`, because the unbracketed form is ambiguous in Lean's term
parser. The meaning is interval composition over the simplified `Seq`
representation in this module. It does not model the full IEEE SVA event-region
scheduling, clocking-block, `disable iff`, local-variable, or empty-match
semantics. -/
notation:55 lhs:56 "##[" n:56 "]" rhs:55 => Delay n lhs rhs

/-- SVA-inspired ranged-delay notation for `DelayRange`.

Semantic note: this chooses a natural-number delay in `[lo, hi]` between the
end of the left `Seq` match and the start of the right `Seq` match. It does not
model the full IEEE SVA sequence-matching rules. -/
notation:55 lhs:56 "##[" lo:56 ":" hi:56 "]" rhs:55 =>
  DelayRange lo hi lhs rhs

/-- SVA-inspired overlapped implication notation for `SeqLeadsTo`.

Semantic note: every match of the antecedent must be followed by a consequent
match starting at the antecedent match's `stop` step. This is the simplified
`Seq` analogue of SVA `|->`, not full SVA implication semantics. -/
infixr:50 " |-> " => SeqLeadsTo

/-- SVA-inspired non-overlapped implication notation for `SeqLeadsToAfter _ _ 1`.

Semantic note: every match of the antecedent must be followed by a consequent
match starting one step after the antecedent match's `stop` step. This is the
simplified `Seq` analogue of SVA `|=>`, not full SVA implication semantics. -/
notation:50 lhs:51 " |=> " rhs:50 => SeqLeadsToAfter lhs rhs 1

/-! ## Trigger / response

Trace-oriented wrappers around the predicate-level `LeadsTo`: a trigger at any
step is answered by a response at (or within a bound of) some later step. -/

/-- `Responds T trigger response` holds when, at every step where `trigger`
holds, `response` holds at some later or equal step. It is the predicate-level
`LeadsTo` lifted onto trace `T`. -/
def Responds {Snapshot : Type} (T : Trace Snapshot) (trigger response : Snapshot → Prop) : Prop :=
  LeadsTo (fun t ↦ trigger (T t)) (fun t ↦ response (T t))

/-- `RespondsWithin T trigger response k`, the bounded form of `Responds`: at
every step where `trigger` holds, `response` holds within `k` steps. -/
def RespondsWithin {Snapshot : Type} (T : Trace Snapshot) (trigger response : Snapshot → Prop)
    (k : Nat) : Prop :=
  ∀ t : Nat, trigger (T t) → EventuallyWithin t k fun t' ↦ response (T t')

/-- `RespondsAfter T trigger response n` holds when `response` holds exactly `n`
steps after every triggering step: SVA `trigger |-> ##n response`. -/
def RespondsAfter {Snapshot : Type} (T : Trace Snapshot) (trigger response : Snapshot → Prop)
    (n : Nat) : Prop :=
  ∀ t : Nat, trigger (T t) → response (T (t + n))

/-- `RespondsAfterRange T trigger response lo hi` holds when `response` holds at
some delay in `[lo, hi]` after every triggering step: SVA
`trigger |-> ##[lo:hi] response`. -/
def RespondsAfterRange {Snapshot : Type} (T : Trace Snapshot) (trigger response : Snapshot → Prop)
    (lo hi : Nat) : Prop :=
  ∀ t : Nat, trigger (T t) → ∃ d, lo ≤ d ∧ d ≤ hi ∧ response (T (t + d))

/-! ## Assumption framing -/

/-- `UnderAssumptions T assumptions P` holds when `P` follows from the per-step
invariant `assumptions` holding at every nonnegative step of `T`. -/
def UnderAssumptions {Snapshot : Type} (T : Trace Snapshot) (assumptions : Snapshot → Prop)
    (P : Prop) : Prop :=
  (∀ t : Nat, assumptions (T t)) → P

/-! ## Event counting

A cumulative event counter: `count ev n` is the number of steps `k < n` at which
the boolean event `ev k` fires. -/

/-- Number of steps `< n` at which `ev` fires. -/
def count (ev : Nat → Bool) : Nat → Nat
  | 0 => 0
  | n + 1 => count ev n + (if ev n then 1 else 0)

end Temporal
end AristotleHWLib
