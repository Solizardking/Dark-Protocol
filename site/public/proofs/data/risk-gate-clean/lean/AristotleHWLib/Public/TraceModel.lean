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

namespace AristotleHWLib

/-- An execution exposes a public snapshot trace and a model-specific state at
each nonnegative step. Public specifications can compare states across executions.
The execution type determines which runs the model admits. -/
class TraceModel (Execution : Type) (Snapshot : outParam Type) where
  toTrace : Execution → Trace Snapshot
  State : Type
  stateAt : Execution → Nat → State

-- Let simplification reach the concrete model's snapshots and states.
attribute [reducible] TraceModel.toTrace TraceModel.State TraceModel.stateAt

/-- An execution described entirely by public snapshots uses the snapshot as its state. -/
abbrev TraceModel.ofTrace {Execution Snapshot : Type} (read : Execution → Trace Snapshot) :
    TraceModel Execution Snapshot where
  toTrace := read
  State := Snapshot
  stateAt e t := read e t

instance {Execution Snapshot : Type} [TraceModel Execution Snapshot] :
    CoeFun Execution (fun _ => Trace Snapshot) where
  coe := TraceModel.toTrace

end AristotleHWLib
