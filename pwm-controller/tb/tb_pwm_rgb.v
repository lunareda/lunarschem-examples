// SPDX-License-Identifier: GPL-3.0-or-later
// Loads two colours and counts the high clock periods of each channel.
`timescale 1ns / 1ps
module tb_pwm_rgb;
  reg         clk = 0;
  reg         rst_n = 0;
  reg         load = 0;
  reg  [11:0] colour = 0;
  wire        red, green, blue;
  integer     r, g, b;

  pwm_rgb dut (
      .clk   (clk),
      .rst_n (rst_n),
      .load  (load),
      .colour(colour),
      .red   (red),
      .green (green),
      .blue  (blue)
  );

  always #10 clk = ~clk;

  task check(input [11:0] value);
    begin
      colour = value;
      load   = 1;
      @(negedge clk) load = 0;
      repeat (32) @(negedge clk);
      r = 0;
      g = 0;
      b = 0;
      repeat (16) begin
        @(negedge clk);
        r = r + red;
        g = g + green;
        b = b + blue;
      end
      if (r != value[11:8]) $error("red is high for %0d periods", r);
      if (g != value[7:4]) $error("green is high for %0d periods", g);
      if (b != value[3:0]) $error("blue is high for %0d periods", b);
    end
  endtask

  initial begin
    repeat (2) @(negedge clk);
    rst_n = 1;
    check(12'hC84);
    check(12'h3A7);
    $display("both colours have the right duty on every channel");
    $finish;
  end
endmodule
