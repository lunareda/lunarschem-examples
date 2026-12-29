// SPDX-License-Identifier: GPL-3.0-or-later
// Counts up past 9, holds, counts down past 0, and checks every step.
`timescale 1ns / 1ps

module tb_digit_counter;
  reg clk = 1'b0;
  reg rst_n = 1'b0;
  reg en = 1'b0;
  reg up = 1'b1;
  wire [3:0] digit;
  wire [6:0] seg;
  wire carry;

  integer i;
  integer expected = 0;
  integer errors = 0;

  digit_counter dut (
      .clk(clk),
      .rst_n(rst_n),
      .en(en),
      .up(up),
      .digit(digit),
      .seg(seg),
      .carry(carry)
  );

  always #10 clk = ~clk;  // 50 MHz

  // One clock, then compare the digit with what it should be.
  task step;
    begin
      @(negedge clk);
      if (en) expected = up ? (expected + 1) % 10 : (expected + 9) % 10;
      if (digit !== expected[3:0]) begin
        errors = errors + 1;
        $display("FAIL at %0t ns: digit is %0d, expected %0d", $time, digit, expected);
      end
    end
  endtask

  initial begin
    repeat (2) @(negedge clk);
    if (digit !== 4'd0 || seg !== 7'b0111111) errors = errors + 1;
    rst_n = 1'b1;

    en = 1'b1;
    for (i = 0; i < 12; i = i + 1) step;  // up: 1 ... 9, 0, 1, 2
    en = 1'b0;
    for (i = 0; i < 3; i = i + 1) step;  // hold at 2
    en = 1'b1;
    up = 1'b0;
    for (i = 0; i < 5; i = i + 1) step;  // down: 1, 0, 9, 8, 7
    if (seg !== 7'b0000111) errors = errors + 1;  // the display shows 7

    if (errors == 0) $display("PASS: the counter counts up, holds and counts down");
    else $display("FAIL: %0d errors", errors);
    $finish;
  end
endmodule
