// SPDX-License-Identifier: GPL-3.0-or-later
// Checks the behavioural ring_divider: q toggles exactly once per rising clk edge, qb is the
// complement of q, and the clk period is six stage delays.
`timescale 1ps / 1ps

module tb_ring_divider;
    wire clk, q, qb;
    ring_divider dut (.clk(clk), .q(q), .qb(qb));

    integer edges = 0;       // rising clk edges
    integer toggles = 0;     // q changes
    integer errors = 0;
    integer since = 0;       // rising clk edges since the last q change
    time    t_last = 0;
    time    period = 0;

    always @(posedge clk) begin
        if (t_last != 0) period = $time - t_last;
        t_last = $time;
        edges = edges + 1;
        since = since + 1;
        if (since > 1) begin
            $display("ERROR at %0t ps: q missed a clk edge", $time);
            errors = errors + 1;
        end
    end

    always @(q) begin
        if ($time > 0) begin
            toggles = toggles + 1;
            if (since != 1) begin
                $display("ERROR at %0t ps: q changed %0d clk edges after its last change", $time, since);
                errors = errors + 1;
            end
            since = 0;
        end
    end

    always @(q or qb) #1 if (qb !== ~q) begin
        $display("ERROR at %0t ps: qb is not the complement of q", $time);
        errors = errors + 1;
    end

    initial begin
        #50000;   // 50 ns, about 40 clk periods
        if (period != 6 * 202) begin
            $display("ERROR: clk period %0t ps, expected %0d ps", period, 6 * 202);
            errors = errors + 1;
        end
        if (toggles != edges && toggles != edges - 1) begin
            $display("ERROR: %0d clk edges but %0d q changes", edges, toggles);
            errors = errors + 1;
        end
        $display("clk period %0t ps (%0.1f MHz), %0d clk edges, %0d q changes", period,
                 1.0e6 / period, edges, toggles);
        if (errors != 0) $fatal(1, "FAIL: %0d error(s)", errors);
        $display("PASS: q toggles once per rising clk edge");
        $finish;
    end
endmodule
