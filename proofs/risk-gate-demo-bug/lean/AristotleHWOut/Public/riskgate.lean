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

public import AristotleHWLib.Public.Enums
public import AristotleHWLib.Public.Rom
public import AristotleHWLib.Public.TraceModel

@[expose] public section

set_option maxRecDepth 100000

namespace risk_gate

structure Input where
  (clk : BitVec 1)
  (loss_amt : BitVec 32)
  (loss_valid : BitVec 1)
  (owner_reset : BitVec 1)
  (req_notional : BitVec 32)
  (req_valid : BitVec 1)
  (rst_n : BitVec 1)
  (window_tick : BitVec 1)

structure Output where
  (grant : BitVec 1)
  (grant_amt : BitVec 32)
  (loss_total : BitVec 32)
  (spent : BitVec 32)
  (tripped : BitVec 1)

structure NamedInternalWires where
  (fits : BitVec 1)
  (loss_sum : BitVec 33)
  (ok : BitVec 1)
  (spent_base : BitVec 32)
  (spent_sum : BitVec 33)

end risk_gate

namespace risk_gate.Interface

structure Snapshot where
  (inputs : risk_gate.Input)
  (outputs : risk_gate.Output)
  (internal : risk_gate.NamedInternalWires)

end risk_gate.Interface