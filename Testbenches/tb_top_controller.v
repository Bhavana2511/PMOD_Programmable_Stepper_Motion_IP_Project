`timescale 1ns / 1ps

module tb_top_controller;
    reg clk = 0;
    reg cpu_resetn = 0;
    reg enc_a = 1;
    reg enc_b = 1;
    reg enc_btn_n = 1;
    reg enc_swt = 0;
    wire [3:0] coil;
    wire [3:0] led;

    always #5 clk = ~clk;

    top_controller #(
        .DEBOUNCE_COUNT(2),
        .MAX_PERIOD(100),
        .SPEED1_PERIOD(80),
        .SPEED2_PERIOD(60),
        .SPEED3_PERIOD(40),
        .RAMP_STEP(10),
        .RAMP_INTERVAL(5)
    ) dut (
        .clk(clk), .cpu_resetn(cpu_resetn),
        .enc_a(enc_a), .enc_b(enc_b),
        .enc_btn_n(enc_btn_n), .enc_swt(enc_swt),
        .coil(coil), .led(led)
    );

    task wait_clocks;
        input integer n;
        integer k;
        begin
            for (k=0; k<n; k=k+1) @(negedge clk);
        end
    endtask

    task apply_state;
        input a;
        input b;
        begin
            @(negedge clk);
            enc_a = a;
            enc_b = b;
            wait_clocks(8);
        end
    endtask

    task positive_encoder_cycle;
        begin
            apply_state(0,1);
            apply_state(0,0);
            apply_state(1,0);
            apply_state(1,1);
        end
    endtask

    initial begin
        wait_clocks(5);
        cpu_resetn = 1;
        wait_clocks(8);

        positive_encoder_cycle();
        wait_clocks(5);
        if (led[1:0] !== 2'd1) begin
            $display("FAIL: speed level 1 not selected, LEDs=%b", led);
            $fatal;
        end

        positive_encoder_cycle();
        positive_encoder_cycle();
        wait_clocks(5);
        if (led[1:0] !== 2'd3) begin
            $display("FAIL: speed level 3 not selected, LEDs=%b", led);
            $fatal;
        end

        // Request a direction change; allow controlled deceleration/restart.
        enc_swt = 1;
        wait_clocks(150);
        if (led[2] !== 1'b1) begin
            $display("FAIL: requested direction was not accepted");
            $fatal;
        end

        // Press active-low encoder button: outputs must be cleared.
        enc_btn_n = 0;
        wait_clocks(10);
        if (led[3] !== 1'b1 || coil !== 4'b0000) begin
            $display("FAIL: stop state LED=%b coil=%b", led, coil);
            $fatal;
        end

        // Stop clears speed selection. Releasing it must not restart by itself.
        enc_btn_n = 1;
        wait_clocks(10);
        if (led[3] !== 1'b0 || led[1:0] !== 2'd0 || coil !== 4'b0000) begin
            $display("FAIL: unsafe automatic restart after stop");
            $fatal;
        end

        $display("PASS: integrated speed selection, direction, stop and recovery");
        $finish;
    end
endmodule
