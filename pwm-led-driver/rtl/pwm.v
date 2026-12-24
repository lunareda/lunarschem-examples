// SPDX-License-Identifier: GPL-3.0-or-later
// Pulse width modulator: `out` is high for `duty` of every 16 clock periods.
// A new `duty` is taken at the start of a period, so that no pulse is cut short.
module pwm (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] duty,
    output reg        out
);

  reg [3:0] count;
  reg [3:0] level;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      count <= 4'd0;
      level <= 4'd0;
      out   <= 1'b0;
    end else begin
      count <= count + 4'd1;
      if (count == 4'd15) level <= duty;
      out <= count < level;
    end

endmodule
