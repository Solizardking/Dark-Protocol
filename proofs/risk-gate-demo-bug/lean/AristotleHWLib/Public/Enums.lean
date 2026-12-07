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

public meta import Lean.Elab.Declaration
public meta import Lean.ReservedNameAction

public meta section

/-!
# Enumeration types

Creates `E.enumToBitVec`, the bit-vector encoding of an enumeration type `E`, in the module that
declares `E`. Lean merges a theorem that two imported modules both declare, but not a definition,
so creating it once, next to `E`, lets the modules that use `E` be imported together.
Enumeration types declared in a `mutual` block or with `class inductive` are not covered.
-/

open Lean Elab Command

namespace AristotleHWLib

/-- Elaborates an `inductive` command and, if it declares an enumeration type `E`, creates
`E.enumToBitVec` through its reserved-name action. If that fails, the definition is still created
on first use. -/
@[command_elab Lean.Parser.Command.declaration, incremental]
def elabInductiveWithEnumToBitVec : CommandElab := fun stx => do
  unless stx[1].isOfKind ``Lean.Parser.Command.inductive do throwUnsupportedSyntax
  elabDeclaration stx
  let declNames ← try resolveGlobalConst stx[1][1][0] catch _ => return
  for declName in declNames do
    if !(← getEnv).isImportedConst declName && (← isEnumType declName) then
      try liftCoreM <| executeReservedNameAction (declName ++ `enumToBitVec) catch _ => pure ()

end AristotleHWLib
