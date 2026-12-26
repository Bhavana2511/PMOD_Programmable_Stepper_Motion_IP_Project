`timescale 1ns / 1ps

module tb_step_timer;
    reg clk = 0;
    reg rst = 1;
    reg en = 0;
    reg [31:0] period = 4;
    wire tick;
    integer cycle_count = 0;
    integer last_tick_cycle = -1;
    integer tick_count = 0;

    always #5 clk = ~clk;

    step_timer dut (
        .clk(clk), .rst(rst), .en(en), .period(period), .tick(tick)
    );

    always @(posedge clk) begin
        cycle_count = cycle_count + 1;
        #1;
        if (tick) begin
            if (last_tick_cycle >= 0 &&
                (cycle_count - last_tick_cycle) != period) begin
                $display("FAIL: tick interval=%0d expected=%0d",
                         cycle_count-last_tick_cycle, period);
                $fatal;
            end
            last_tick_cycle = cycle_count;
            tick_count = tick_count + 1;
        end
    end

    initial begin
        repeat (3) @(negedge clk);
        rst = 0;
        en = 1;
        repeat (30) @(negedge clk);
        if (tick_count < 5) begin
            $display("FAIL: insufficient timer ticks=%0d", tick_count);
            $fatal;
        end
        en = 0;
        repeat (3) @(negedge clk);
        if (tick !== 1'b0) begin
            $display("FAIL: tick not low after disable");
            $fatal;
        end
        $display("PASS: timer period and disable behavior, ticks=%0d", tick_count);
        $finish;
    end
endmodule
