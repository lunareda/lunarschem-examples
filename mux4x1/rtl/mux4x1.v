// SPDX-License-Identifier: GPL-3.0-or-later
// 4-to-1 multiplexer: the number on `s` says which bit of `d` goes to `y`.
module mux4x1 (
    input  [3:0] d,
    input  [1:0] s,
    output       y
);
  assign y = d[s];
endmodule
