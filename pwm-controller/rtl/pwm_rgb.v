// SPDX-License-Identifier: GPL-3.0-or-later
// Three PWM channels for a colour LED, with one register for the colour.
module pwm_rgb (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        load,
    input  wire [11:0] colour,
    output wire        red,
    output wire        green,
    output wire        blue
);

  reg [11:0] level;

  always @(posedge clk or negedge rst_n)
    if (!rst_n) level <= 12'd0;
    else if (load) level <= colour;

  pwm u_red (
      .clk  (clk),
      .rst_n(rst_n),
      .duty (level[11:8]),
      .out  (red)
  );

  pwm u_green (
      .clk  (clk),
      .rst_n(rst_n),
      .duty (level[7:4]),
      .out  (green)
  );

  pwm u_blue (
      .clk  (clk),
      .rst_n(rst_n),
      .duty (level[3:0]),
      .out  (blue)
  );

endmodule
