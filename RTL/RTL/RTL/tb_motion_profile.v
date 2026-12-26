`timescale 1ns / 1ps

module tb_motion_profile;
    reg clk = 0;
    reg rst = 1;
    reg emergency_stop = 0;
    reg [31:0] target_period = 0;
    reg requested_dir = 0;
    wire [31:0] current_period;
    wire run_enable;
    wire accepted_dir;

    always #5 clk = ~clk;

    motion_profile #(
        .MAX_PERIOD(1000), .RAMP_STEP(100), .RAMP_INTERVAL(5)
    ) dut (
        .clk(clk), .rst(rst), .emergency_stop(emergency_stop),
        .target_period(target_period), .requested_dir(requested_dir),
        .current_period(current_period), .run_enable(run_enable),
        .accepted_dir(accepted_dir)
    );

    task wait_clocks;
        input integer n;
        integer k;
        begin
            for (k=0; k<n; k=k+1) @(negedge clk);
        end
    endtask

    initial begin
        wait_clocks(4);
        rst = 0;

        // Accelerate from MAX_PERIOD to target period 700.
        target_period = 700;
        wait_clocks(60);
        if (current_period !== 700 || !run_enable) begin
            $display("FAIL: acceleration current=%0d enable=%b",
                     current_period, run_enable);
            $fatal;
        end
        $display("PASS: acceleration reached period 700");

        // Decelerate to stop.
        target_period = 0;
        wait_clocks(60);
        if (current_period !== 1000 || run_enable) begin
            $display("FAIL: deceleration current=%0d enable=%b",
                     current_period, run_enable);
            $fatal;
        end
        $display("PASS: deceleration reached stopped state");

        // Restart, then request reverse direction.
        target_period = 700;
        wait_clocks(60);
        if (!run_enable) begin
            $display("FAIL: restart did not enable motion");
            $fatal;
        end

        requested_dir = 1;
        wait_clocks(80);
        if (accepted_dir !== 1'b1 || !run_enable) begin
            $display("FAIL: direction change accepted=%b enable=%b",
                     accepted_dir, run_enable);
            $fatal;
        end
        $display("PASS: direction reversal completed after deceleration");

        emergency_stop = 1;
        wait_clocks(2);
        if (run_enable || current_period !== 1000) begin
            $display("FAIL: emergency stop did not force stopped state");
            $fatal;
        end
        $display("PASS: stop command forces disabled state");
        $finish;
    end
endmodule
