`timescale 1ns / 1ps

module tb_phase_seq;
    reg clk = 0;
    reg rst = 1;
    reg en = 0;
    reg tick = 0;
    reg dir = 1;
    wire [3:0] coil;

    always #5 clk = ~clk;

    phase_seq dut (
        .clk(clk), .rst(rst), .en(en), .tick(tick),
        .dir(dir), .coil(coil)
    );

    task pulse_tick;
        input [3:0] expected;
        begin
            @(negedge clk); tick = 1;
            @(posedge clk); #1;
            if (coil !== expected) begin
                $display("FAIL: got=%b expected=%b", coil, expected);
                $fatal;
            end
            @(negedge clk); tick = 0;
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        rst = 0;
        en = 1;

        pulse_tick(4'b1100);
        pulse_tick(4'b0110);
        pulse_tick(4'b0011);
        pulse_tick(4'b1001);

        dir = 0;
        pulse_tick(4'b1001);
        pulse_tick(4'b0011);
        pulse_tick(4'b0110);
        pulse_tick(4'b1100);

        @(negedge clk); en = 0;
        @(posedge clk); #1;
        if (coil !== 4'b0000) begin
            $display("FAIL: outputs not cleared when disabled");
            $fatal;
        end

        $display("PASS: forward/reverse full-step sequence and output disable");
        $finish;
    end
endmodule
