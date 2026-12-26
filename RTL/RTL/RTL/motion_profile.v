`timescale 1ns / 1ps

module motion_profile #(
    parameter [31:0] MAX_PERIOD      = 25000000,
    parameter [31:0] RAMP_STEP       = 100000,
    parameter integer RAMP_INTERVAL = 100000
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        emergency_stop,
    input  wire [31:0] target_period,
    input  wire        requested_dir,
    output reg  [31:0] current_period,
    output reg         run_enable,
    output reg         accepted_dir
);

    reg [31:0] ramp_count;

    // current_period is the number of 100 MHz clock cycles between
    // successive phase advances. A smaller period means faster motion.
    // Direction changes are accepted only after ramping to MAX_PERIOD
    // and disabling the step sequence.
    always @(posedge clk) begin
        if (rst || emergency_stop) begin
            current_period <= MAX_PERIOD;
            run_enable     <= 1'b0;
            accepted_dir   <= requested_dir;
            ramp_count     <= 32'd0;
        end else if (ramp_count >= RAMP_INTERVAL - 1) begin
            ramp_count <= 32'd0;

            if (requested_dir != accepted_dir) begin
                if (current_period < MAX_PERIOD) begin
                    if ((MAX_PERIOD - current_period) <= RAMP_STEP)
                        current_period <= MAX_PERIOD;
                    else
                        current_period <= current_period + RAMP_STEP;
                end else begin
                    run_enable   <= 1'b0;
                    accepted_dir <= requested_dir;
                end
            end else if (target_period == 0) begin
                if (current_period < MAX_PERIOD) begin
                    if ((MAX_PERIOD - current_period) <= RAMP_STEP)
                        current_period <= MAX_PERIOD;
                    else
                        current_period <= current_period + RAMP_STEP;
                end else begin
                    run_enable <= 1'b0;
                end
            end else begin
                run_enable <= 1'b1;

                if (current_period > target_period) begin
                    if ((current_period - target_period) <= RAMP_STEP)
                        current_period <= target_period;
                    else
                        current_period <= current_period - RAMP_STEP;
                end else if (current_period < target_period) begin
                    if ((target_period - current_period) <= RAMP_STEP)
                        current_period <= target_period;
                    else
                        current_period <= current_period + RAMP_STEP;
                end
            end
        end else begin
            ramp_count <= ramp_count + 1'b1;
        end
    end

endmodule
