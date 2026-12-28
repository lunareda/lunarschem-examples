// SPDX-License-Identifier: GPL-3.0-or-later
// Tries every value of the inputs with every value of the select: 64 cases.
`timescale 1ns / 1ps
module tb_mux4x1;
  reg     [3:0] d = 0;
  reg     [1:0] s = 0;
  wire          y;
  reg           expected;
  integer       value;
  integer       errors = 0;

  mux4x1 dut (
      .d(d),
      .s(s),
      .y(y)
  );

  initial begin
    for (value = 0; value < 64; value = value + 1) begin
      {s, d} = value[5:0];
      case (s)
        2'd0: expected = d[0];
        2'd1: expected = d[1];
        2'd2: expected = d[2];
        2'd3: expected = d[3];
      endcase
      #10;
      if (y !== expected) begin
        errors = errors + 1;
        $error("d = %b and s = %0d give y = %b", d, s, y);
      end
    end
    if (errors == 0) $display("y is the chosen input in all 64 cases");
    $finish;
  end
endmodule
