// SPDX-License-Identifier: GPL-3.0-or-later
// A digit counter: counts 0 to 9, up or down, and drives a seven-segment display.
module digit_counter (
    input  wire       clk,
    input  wire       rst_n,  // low: back to 0
    input  wire       en,     // high: count, low: hold
    input  wire       up,     // high: count up, low: count down
    output reg  [3:0] digit,
    output reg  [6:0] seg,    // segments g f e d c b a, high = on
    output wire       carry   // high when the next step wraps around
);

  assign carry = en & (up ? (digit == 4'd9) : (digit == 4'd0));

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) digit <= 4'd0;
    else if (en) begin
      if (carry) digit <= up ? 4'd0 : 4'd9;
      else digit <= up ? digit + 4'd1 : digit - 4'd1;
    end
  end

  always @(*) begin
    case (digit)
      4'd0: seg = 7'b0111111;
      4'd1: seg = 7'b0000110;
      4'd2: seg = 7'b1011011;
      4'd3: seg = 7'b1001111;
      4'd4: seg = 7'b1100110;
      4'd5: seg = 7'b1101101;
      4'd6: seg = 7'b1111101;
      4'd7: seg = 7'b0000111;
      4'd8: seg = 7'b1111111;
      4'd9: seg = 7'b1101111;
      default: seg = 7'b0000000;
    endcase
  end

endmodule
