// SPDX-License-Identifier: GPL-3.0-or-later
// Counts the high clock periods of `out` for every duty value.
`timescale 1ns / 1ps
module tb_pwm;
  reg           clk = 0;
  reg           rst_n = 0;
  reg     [3:0] duty = 0;
  wire          out;
  integer       value;
  integer       high;

  pwm dut (
      .clk  (clk),
      .rst_n(rst_n),
      .duty (duty),
      .out  (out)
  );

  always #10 clk = ~clk;

  initial begin
    repeat (2) @(negedge clk);
    rst_n = 1;
    for (value = 0; value < 16; value = value + 1) begin
      duty = value[3:0];
      // The period after the next one has the new value for sure.
      repeat (32) @(negedge clk);
      high = 0;
      repeat (16) begin
        @(negedge clk);
        if (out) high = high + 1;
      end
      if (high != value) $error("duty %0d gives %0d high periods", value, high);
    end
    $display("every duty value has its number of high periods");
    $finish;
  end
endmodule
