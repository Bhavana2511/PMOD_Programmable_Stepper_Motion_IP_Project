`timescale 1ns / 1ps

module tb_quadrature_decoder;
    reg clk = 0;
    reg rst = 1;
    reg enc_a = 1;
    reg enc_b = 1;
    wire step_event;
    wire step_dir;
    integer cw_events = 0;
    integer ccw_events = 0;

    always #5 clk = ~clk;

    quadrature_decoder #(.DEBOUNCE_COUNT(2)) dut (
        .clk(clk), .rst(rst), .enc_a(enc_a), .enc_b(enc_b),
        .step_event(step_event), .step_dir(step_dir)
    );

    always @(posedge clk) begin
        if (!rst && step_event) begin
            if (step_dir) cw_events = cw_events + 1;
            else ccw_events = ccw_events + 1;
        end
    end

    task apply_state;
        input a;
        input b;
        begin
            @(negedge clk);
            enc_a = a;
            enc_b = b;
            repeat (8) @(negedge clk);
        end
    endtask

    initial begin
        repeat (5) @(negedge clk);
        rst = 0;
        repeat (5) @(negedge clk);

        // Positive direction: 11 -> 01 -> 00 -> 10 -> 11.
        apply_state(0,1);
        apply_state(0,0);
        apply_state(1,0);
        apply_state(1,1);
        repeat (5) @(negedge clk);

        if (cw_events != 1) begin
            $display("FAIL: expected one positive event, got %0d", cw_events);
            $fatal;
        end

        // Negative direction: 11 -> 10 -> 00 -> 01 -> 11.
        apply_state(1,0);
        apply_state(0,0);
        apply_state(0,1);
        apply_state(1,1);
        repeat (5) @(negedge clk);

        if (ccw_events != 1) begin
            $display("FAIL: expected one negative event, got %0d", ccw_events);
            $fatal;
        end

        $display("PASS: quadrature decoder CW=%0d CCW=%0d",
                 cw_events, ccw_events);
        $finish;
    end
endmodule
