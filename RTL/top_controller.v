`timescale 1ns / 1ps

module top_controller #(
    parameter integer DEBOUNCE_COUNT = 100000,
    parameter [31:0] MAX_PERIOD      = 25000000,
    parameter [31:0] SPEED1_PERIOD   = 20000000,
    parameter [31:0] SPEED2_PERIOD   = 12000000,
    parameter [31:0] SPEED3_PERIOD   = 8000000,
    parameter [31:0] RAMP_STEP       = 100000,
    parameter integer RAMP_INTERVAL = 100000
)(
    input  wire       clk,
    input  wire       cpu_resetn,
    input  wire       enc_a,
    input  wire       enc_b,
    input  wire       enc_btn_n,
    input  wire       enc_swt,
    output wire [3:0] coil,
    output wire [3:0] led
);

    // Active-low external reset
    wire rst = ~cpu_resetn;

    wire step_event;
    wire step_dir;

    // ------------------------------------------------
    // Synchronizers for encoder pushbutton and switch
    // ------------------------------------------------

    (* ASYNC_REG = "TRUE" *) reg btn_meta;
    (* ASYNC_REG = "TRUE" *) reg btn_sync;

    (* ASYNC_REG = "TRUE" *) reg sw_meta;
    (* ASYNC_REG = "TRUE" *) reg sw_sync;

    // Pushbutton signal is active HIGH when pressed
    reg btn_clean;

    reg sw_clean;

    reg [31:0] btn_count;
    reg [31:0] sw_count;

    always @(posedge clk) begin
        if (rst) begin
            btn_meta  <= 1'b0;
            btn_sync  <= 1'b0;
            btn_clean <= 1'b0;

            sw_meta   <= 1'b0;
            sw_sync   <= 1'b0;
            sw_clean  <= 1'b0;

            btn_count <= 32'd0;
            sw_count  <= 32'd0;
        end
        else begin

            btn_meta <= enc_btn_n;
            btn_sync <= btn_meta;

            sw_meta <= enc_swt;
            sw_sync <= sw_meta;

            // Pushbutton debounce
            if (btn_sync == btn_clean)
                btn_count <= 32'd0;
            else if (btn_count >= DEBOUNCE_COUNT - 1) begin
                btn_clean <= btn_sync;
                btn_count <= 32'd0;
            end
            else
                btn_count <= btn_count + 1'b1;

            // Slide switch debounce
            if (sw_sync == sw_clean)
                sw_count <= 32'd0;
            else if (sw_count >= DEBOUNCE_COUNT - 1) begin
                sw_clean <= sw_sync;
                sw_count <= 32'd0;
            end
            else
                sw_count <= sw_count + 1'b1;

        end
    end

    // ------------------------------------------------
    // Stop and direction control
    // ------------------------------------------------

    // Pmod ENC pushbutton: HIGH when pressed
    wire emergency_stop = btn_clean;

    // Slide switch controls requested direction
    wire requested_dir = sw_clean;

    // ------------------------------------------------
    // Speed selection
    // ------------------------------------------------

    reg [1:0] speed_level;
    reg [31:0] target_period;

    wire [31:0] current_period;
    wire run_enable;
    wire accepted_dir;
    wire tick;

    // ------------------------------------------------
    // Quadrature encoder decoder
    // ------------------------------------------------

    quadrature_decoder #(
    .DEBOUNCE_COUNT(DEBOUNCE_COUNT)
) encoder_inst (
    .clk(clk),
    .rst(rst),
    .enc_a(enc_a),
    .enc_b(enc_b),
    .step_event(step_event),
    .step_dir(step_dir)
);

    // ------------------------------------------------
    // Speed-level control
    // ------------------------------------------------

    always @(posedge clk) begin
        if (rst || emergency_stop)
            speed_level <= 2'd0;

        else if (step_event) begin

            if (step_dir && speed_level < 2'd3)
                speed_level <= speed_level + 1'b1;

            else if (!step_dir && speed_level > 2'd0)
                speed_level <= speed_level - 1'b1;

        end
    end

    // ------------------------------------------------
    // Speed level to target period
    // ------------------------------------------------

    always @(*) begin
        case (speed_level)

            2'd0: target_period = 32'd0;
            2'd1: target_period = SPEED1_PERIOD;
            2'd2: target_period = SPEED2_PERIOD;
            2'd3: target_period = SPEED3_PERIOD;

            default: target_period = 32'd0;

        endcase
    end

    // ------------------------------------------------
    // Motion profile
    // ------------------------------------------------

    motion_profile #(
        .MAX_PERIOD(MAX_PERIOD),
        .RAMP_STEP(RAMP_STEP),
        .RAMP_INTERVAL(RAMP_INTERVAL)
    ) motion_inst (
        .clk(clk),
        .rst(rst),
        .emergency_stop(emergency_stop),
        .target_period(target_period),
        .requested_dir(requested_dir),
        .current_period(current_period),
        .run_enable(run_enable),
        .accepted_dir(accepted_dir)
    );

    // ------------------------------------------------
    // Step timer
    // ------------------------------------------------

    step_timer timer_inst (
        .clk(clk),
        .rst(rst),
        .en(run_enable && !emergency_stop),
        .period(current_period),
        .tick(tick)
    );

    // ------------------------------------------------
    // Motor phase sequencer
    // ------------------------------------------------

    phase_seq phase_inst (
        .clk(clk),
        .rst(rst),
        .en(run_enable && !emergency_stop),
        .tick(tick),
        .dir(accepted_dir),
        .coil(coil)
    );

    // ------------------------------------------------
    // Diagnostic LEDs
    // LED1:0 = speed level
    // LED2   = accepted direction
    // LED3   = emergency-stop status
    // ------------------------------------------------

    assign led[1:0] = speed_level;
    assign led[2]   = accepted_dir;
    assign led[3]   = emergency_stop;

endmodule
