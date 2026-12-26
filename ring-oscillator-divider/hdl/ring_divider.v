// SPDX-License-Identifier: GPL-3.0-or-later
// Behavioural model of the ring oscillator and divide-by-two (designs/ring_divider.lsch).
// Delays are the typical-corner (tt, 1.8 V, 27 °C) values from the transistor-level runs:
// one delay stage (seven clock inverters) 202 ps, flip-flop clk-to-q 186 ps.
`timescale 1ps / 1ps

// One inverting delay stage. INIT sets the node's power-up value, so that the ring starts with
// one edge travelling round it (the transistor-level ring finds this state by itself).
module dly_inv #(parameter integer TPD = 202, parameter INIT = 1'b0) (
    input  wire a,
    output reg  y
);
    initial y = INIT;
    always @(a) y <= #TPD ~a;
endmodule

// Divide-by-two: a D flip-flop with D tied to its inverted output.
module div2 #(parameter integer TCQ = 186) (
    input  wire clk,
    output reg  q,
    output wire qb
);
    initial q = 1'b0;
    assign qb = ~q;
    always @(posedge clk) q <= #TCQ qb;
endmodule

module ring_divider (
    output wire clk,
    output wire q,
    output wire qb
);
    wire n1, n2;
    dly_inv #(.INIT(1'b1)) xinv1 (.a(clk), .y(n1));
    dly_inv #(.INIT(1'b0)) xinv2 (.a(n1),  .y(n2));
    dly_inv #(.INIT(1'b0)) xinv3 (.a(n2),  .y(clk));
    div2 xdff (.clk(clk), .q(q), .qb(qb));
endmodule
