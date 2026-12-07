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
public import AristotleHWOut.Public.SVA_riskgate

@[expose] public section

set_option maxRecDepth 100000

/--
Universally quantified over the chosen execution model.

```systemverilog
a_window_cap: assert property (@(posedge clk) disable iff (!rst_n)
        spent <= MAX_WINDOW_SPEND);
```
-/
def risk_gate.a_window_cap (execution : Type) [AristotleHWLib.TraceModel execution _root_.risk_gate.Interface.Snapshot] : Prop :=
  ∀ _v2l_trace : execution, _root_.risk_gate.SVA.Formula.a_window_cap _v2l_trace

/--
Universally quantified over the chosen execution model.

```systemverilog
a_trade_cap: assert property (@(posedge clk) disable iff (!rst_n)
        grant |-> (grant_amt != '0 && grant_amt <= MAX_NOTIONAL));
```
-/
def risk_gate.a_trade_cap (execution : Type) [AristotleHWLib.TraceModel execution _root_.risk_gate.Interface.Snapshot] : Prop :=
  ∀ _v2l_trace : execution, _root_.risk_gate.SVA.Formula.a_trade_cap _v2l_trace

/--
Universally quantified over the chosen execution model.

```systemverilog
a_tripped_blocks: assert property (@(posedge clk) disable iff (!rst_n)
        $past(tripped) && $past(rst_n) |-> !grant);
```
-/
def risk_gate.a_tripped_blocks (execution : Type) [AristotleHWLib.TraceModel execution _root_.risk_gate.Interface.Snapshot] : Prop :=
  ∀ _v2l_trace : execution, _root_.risk_gate.SVA.Formula.a_tripped_blocks _v2l_trace

/--
Requires a witness in the chosen execution model. To add environment assumptions, conjoin their underlying property formulas with this property's cover condition on the same execution.

```systemverilog
c_can_trip: cover property (@(posedge clk) disable iff (!rst_n)
        $rose(tripped));
```
-/
def risk_gate.c_can_trip (execution : Type) [AristotleHWLib.TraceModel execution _root_.risk_gate.Interface.Snapshot] : Prop :=
  ∃ _v2l_trace : execution, _root_.risk_gate.SVA.Formula.c_can_trip _v2l_trace