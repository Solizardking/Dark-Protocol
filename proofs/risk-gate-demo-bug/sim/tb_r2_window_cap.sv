// Directed replay of the shortest counterexample to R-2 (a_window_cap) on
// risk_gate.sv built with DEMO_CAP_BUG and default parameters.
//
// Cycle 0      : rst_n = 0 (reset), all other inputs 0
// Cycles 1..5  : rst_n = 1, req_valid = 1, req_notional = 500000,
//                window_tick = 0, loss_valid = 0, loss_amt = 0, owner_reset = 0
// Cycle 6      : same inputs as cycles 1..5 (any inputs would do)
// After the 5th granted request, spent = 2500000 > MAX_WINDOW_SPEND = 2000000;
// a_window_cap fails when it samples spent at the next rising edge of clk.
//
// Inputs change only on the falling edge of clk, so every rising edge samples
// stable values.
module tb_r2_window_cap;
  logic        clk = 1'b0;
  logic        rst_n, window_tick, req_valid, loss_valid, owner_reset;
  logic [31:0] req_notional, loss_amt;
  logic        grant, tripped;
  logic [31:0] grant_amt, spent, loss_total;

  risk_gate dut (
    .clk, .rst_n, .window_tick, .req_valid, .req_notional,
    .loss_valid, .loss_amt, .owner_reset,
    .grant, .grant_amt, .tripped, .spent, .loss_total
  );

  always #5 clk = ~clk;   // rising edges at 5, 15, 25, ... time units

  int cycle = 0;
  bit violated = 0;

  // Monitor: sample at every rising edge (values before the update, as SVA does).
  always @(posedge clk) begin
    $display("edge %0d @%0t: rst_n=%0b window_tick=%0b req_valid=%0b req_notional=%0d loss_valid=%0b loss_amt=%0d owner_reset=%0b | spent(sampled)=%0d grant=%0b grant_amt=%0d",
             cycle, $time, rst_n, window_tick, req_valid, req_notional, loss_valid, loss_amt, owner_reset,
             spent, grant, grant_amt);
    if (rst_n && spent > 32'd2_000_000) begin
      $display("FAIL: R-2 window cap violated at edge %0d: spent = %0d > MAX_WINDOW_SPEND = 2000000", cycle, spent);
      violated = 1;
    end
    cycle <= cycle + 1;
  end

  initial begin
    $dumpfile("sim/r2_window_cap_cex.vcd");
    $dumpvars(0, tb_r2_window_cap);
    // Cycle 0: reset
    rst_n = 1'b0; window_tick = 1'b0; req_valid = 1'b0; req_notional = '0;
    loss_valid = 1'b0; loss_amt = '0; owner_reset = 1'b0;
    @(negedge clk);
    // Cycles 1..6: five (and one more) maximal requests, no window tick
    rst_n = 1'b1; req_valid = 1'b1; req_notional = 32'd500_000;
    repeat (6) @(negedge clk);
    #1;
    if (violated) $display("RESULT: counterexample reproduced");
    else          $display("RESULT: no violation observed");
    $finish;
  end
endmodule
