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
public import AristotleHWLib.Public.SVA
public import AristotleHWOut.Public.riskgate

@[expose] public section

set_option maxRecDepth 100000

namespace risk_gate.SVA

/--
```systemverilog
a_window_cap: assert property (@(posedge clk) disable iff (!rst_n)
        spent <= MAX_WINDOW_SPEND);
```
-/
def Formula.a_window_cap (_v2l_trace : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) : Prop :=
  AristotleHWLib.SVA.Property.HoldsOn (fun _v2l_old _v2l_next => BitVec.ofBool (AristotleHWLib.posedge _v2l_old.inputs.clk _v2l_next.inputs.clk) != 0#1)
    (AristotleHWLib.SVA.Property.disableIff
      (fun (_v2l_global : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_step : Int) =>
        let _v2l_state := _v2l_global _v2l_step
        BitVec.ofBool (~~~_v2l_state.inputs.rst_n != 0#1))
      (AristotleHWLib.SVA.Property.weak
        (AristotleHWLib.SVA.Sequence.atom fun (_v2l_view : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_tick : Int) =>
          let _v2l_state := _v2l_view _v2l_tick
          BitVec.ofBool (BitVec.ofBool (BitVec.ule _v2l_state.outputs.spent 2000000#32) != 0#1))))
    _v2l_trace

/--
```systemverilog
a_trade_cap: assert property (@(posedge clk) disable iff (!rst_n)
        grant |-> (grant_amt != '0 && grant_amt <= MAX_NOTIONAL));
```
-/
def Formula.a_trade_cap (_v2l_trace : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) : Prop :=
  AristotleHWLib.SVA.Property.HoldsOn (fun _v2l_old _v2l_next => BitVec.ofBool (AristotleHWLib.posedge _v2l_old.inputs.clk _v2l_next.inputs.clk) != 0#1)
    (AristotleHWLib.SVA.Property.disableIff
      (fun (_v2l_global : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_step : Int) =>
        let _v2l_state := _v2l_global _v2l_step
        BitVec.ofBool (~~~_v2l_state.inputs.rst_n != 0#1))
      (AristotleHWLib.SVA.Property.overlappedImplication
        (AristotleHWLib.SVA.Sequence.atom fun (_v2l_view : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_tick : Int) =>
          let _v2l_state := _v2l_view _v2l_tick
          BitVec.ofBool (_v2l_state.outputs.grant != 0#1))
        (AristotleHWLib.SVA.Property.weak
          (AristotleHWLib.SVA.Sequence.atom fun (_v2l_view : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_tick : Int) =>
            let _v2l_state := _v2l_view _v2l_tick
            BitVec.ofBool (BitVec.ofBool (_v2l_state.outputs.grant_amt != 0#32) &&& BitVec.ofBool (BitVec.ule _v2l_state.outputs.grant_amt 500000#32) != 0#1)))))
    _v2l_trace

/--
```systemverilog
a_tripped_blocks: assert property (@(posedge clk) disable iff (!rst_n)
        $past(tripped) && $past(rst_n) |-> !grant);
```
-/
def Formula.a_tripped_blocks (_v2l_trace : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) : Prop :=
  AristotleHWLib.SVA.Property.HoldsOn (fun _v2l_old _v2l_next => BitVec.ofBool (AristotleHWLib.posedge _v2l_old.inputs.clk _v2l_next.inputs.clk) != 0#1)
    (AristotleHWLib.SVA.Property.disableIff
      (fun (_v2l_global : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_step : Int) =>
        let _v2l_state := _v2l_global _v2l_step
        BitVec.ofBool (~~~_v2l_state.inputs.rst_n != 0#1))
      (AristotleHWLib.SVA.Property.overlappedImplication
        (AristotleHWLib.SVA.Sequence.atom fun (_v2l_view : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_tick : Int) =>
          let _v2l_state := _v2l_view _v2l_tick
          BitVec.ofBool
            (AristotleHWLib.SVA.past
                  (fun _v2l_view _v2l_tick =>
                    let _v2l_state := _v2l_view _v2l_tick
                    _v2l_state.outputs.tripped)
                  1 _v2l_view _v2l_tick &&&
                AristotleHWLib.SVA.past
                  (fun _v2l_view _v2l_tick =>
                    let _v2l_state := _v2l_view _v2l_tick
                    _v2l_state.inputs.rst_n)
                  1 _v2l_view _v2l_tick !=
              0#1))
        (AristotleHWLib.SVA.Property.weak
          (AristotleHWLib.SVA.Sequence.atom fun (_v2l_view : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_tick : Int) =>
            let _v2l_state := _v2l_view _v2l_tick
            BitVec.ofBool (~~~_v2l_state.outputs.grant != 0#1)))))
    _v2l_trace

/--
```systemverilog
c_can_trip: cover property (@(posedge clk) disable iff (!rst_n)
        $rose(tripped));
```
-/
def Formula.c_can_trip (_v2l_trace : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) : Prop :=
  AristotleHWLib.SVA.Property.CoveredOn (fun _v2l_old _v2l_next => BitVec.ofBool (AristotleHWLib.posedge _v2l_old.inputs.clk _v2l_next.inputs.clk) != 0#1)
    (AristotleHWLib.SVA.Property.disableIffPass
      (fun (_v2l_global : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_step : Int) =>
        let _v2l_state := _v2l_global _v2l_step
        BitVec.ofBool (~~~_v2l_state.inputs.rst_n != 0#1))
      (AristotleHWLib.SVA.Property.strong
        (AristotleHWLib.SVA.Sequence.atom fun (_v2l_view : AristotleHWLib.Trace _root_.risk_gate.Interface.Snapshot) (_v2l_tick : Int) =>
          let _v2l_state := _v2l_view _v2l_tick
          BitVec.ofBool
            (AristotleHWLib.SVA.rose
                (fun _v2l_view _v2l_tick =>
                  let _v2l_state := _v2l_view _v2l_tick
                  _v2l_state.outputs.tripped)
                _v2l_view _v2l_tick !=
              0#1))))
    _v2l_trace

end risk_gate.SVA