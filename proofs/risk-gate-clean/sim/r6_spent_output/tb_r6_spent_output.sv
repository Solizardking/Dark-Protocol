// Directed replay for requirement R-6, literal reading using the `spent` output.
//
// Literal reading: "grant is high at the next rising edge exactly when, at this edge,
// req_valid && !tripped && req_notional != 0 && req_notional <= MAX_NOTIONAL &&
// spent + req_notional <= MAX_WINDOW_SPEND".
//
// Stimulus (inputs held constant over each clock cycle, sampled at the rising edge):
//   edge 0      : rst_n = 0                                    (reset)
//   edges 1..4  : rst_n = 1, req_valid = 1, req_notional = 500000, window_tick = 0
//                 -> four grants, spent reaches 2000000
//   edge 5      : rst_n = 1, req_valid = 1, req_notional = 500000, window_tick = 1
//                 -> spent + req_notional = 2500000 > 2000000, yet the request is
//                    granted, because window_tick restarts the window spend at 0.
//   edge 6      : same inputs as edge 5; grant is observed here (value sampled at the
//                 next rising edge after edge 5).
// Exits with status 0 and prints "CONFIRMED" when the literal reading is violated.
module tb_r6_spent_output;
  localparam logic [31:0] MAX_WINDOW_SPEND = 32'd2_000_000;

  logic        clk = 1'b0;
  logic        rst_n = 1'b0;
  logic        window_tick = 1'b0;
  logic        req_valid = 1'b0;
  logic [31:0] req_notional = '0;
  logic        loss_valid = 1'b0;
  logic [31:0] loss_amt = '0;
  logic        owner_reset = 1'b0;
  logic        grant;
  logic [31:0] grant_amt;
  logic        tripped;
  logic [31:0] spent;
  logic [31:0] loss_total;

  risk_gate dut (
      .clk(clk), .rst_n(rst_n), .window_tick(window_tick), .req_valid(req_valid),
      .req_notional(req_notional), .loss_valid(loss_valid), .loss_amt(loss_amt),
      .owner_reset(owner_reset), .grant(grant), .grant_amt(grant_amt),
      .tripped(tripped), .spent(spent), .loss_total(loss_total));

  // Values sampled just before the rising edge under test (edge 5).
  logic [31:0] s_spent, s_req;
  logic        s_tick, s_valid, s_tripped, s_rst_n;
  bit          literal_cond;

  task automatic show(input int edge_idx);
    $display("edge %0d sampled: rst_n=%0d window_tick=%0d req_valid=%0d req_notional=%0d | tripped=%0d spent=%0d grant=%0d grant_amt=%0d",
             edge_idx, rst_n, window_tick, req_valid, req_notional, tripped, spent, grant,
             grant_amt);
  endtask

  initial begin
    $dumpfile("sim/r6_spent_output/r6_spent_output.vcd");
    $dumpvars(0, tb_r6_spent_output);

    // edge 0: reset
    rst_n = 1'b0; #4 show(0); #1 clk = 1'b1; #5 clk = 1'b0;
    // edges 1..4: four requests of 500000
    for (int e = 1; e <= 4; e++) begin
      rst_n = 1'b1; window_tick = 1'b0; req_valid = 1'b1; req_notional = 32'd500_000;
      #4 show(e); #1 clk = 1'b1; #5 clk = 1'b0;
    end
    // edge 5: request of 500000 together with window_tick
    rst_n = 1'b1; window_tick = 1'b1; req_valid = 1'b1; req_notional = 32'd500_000;
    #4 show(5);
    s_spent = spent; s_req = req_notional; s_tick = window_tick; s_valid = req_valid;
    s_tripped = tripped; s_rst_n = rst_n;
    #1 clk = 1'b1; #5 clk = 1'b0;
    // edge 6: next rising edge, grant observed here
    #4 show(6);

    literal_cond = s_valid && !s_tripped && (s_req != 0) && (s_req <= 32'd500_000)
                   && ({1'b0, s_spent} + {1'b0, s_req} <= {1'b0, MAX_WINDOW_SPEND});
    $display("at edge 5: rst_n=%0d window_tick=%0d spent=%0d req_notional=%0d spent+req=%0d (cap %0d)",
             s_rst_n, s_tick, s_spent, s_req, s_spent + s_req, MAX_WINDOW_SPEND);
    $display("literal R-6 condition at edge 5 = %0d, grant at edge 6 = %0d", literal_cond, grant);

    #1 clk = 1'b1; #5 clk = 1'b0;

    if (s_rst_n == 1'b1 && s_tick == 1'b1 && s_tripped == 1'b0 &&
        ({1'b0, s_spent} + {1'b0, s_req} > {1'b0, MAX_WINDOW_SPEND}) &&
        grant == 1'b1 && literal_cond == 1'b0) begin
      $display("CONFIRMED: grant=1 at the next edge although spent+req_notional > MAX_WINDOW_SPEND (window_tick=1); the literal spent-output reading of R-6 is violated.");
      $finish;
    end else begin
      $display("FAIL: expected violation not reproduced");
      $fatal(1);
    end
  end
endmodule
