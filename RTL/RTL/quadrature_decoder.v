`timescale 1ns / 1ps

module quadrature_decoder #(
    parameter integer DEBOUNCE_COUNT = 100000
)(
    input  wire clk,
    input  wire rst,
    input  wire enc_a,
    input  wire enc_b,
    output reg  step_event,
    output reg  step_dir
);

    // Two-stage synchronizers for encoder inputs
    (* ASYNC_REG = "TRUE" *) reg a_meta, a_sync;
    (* ASYNC_REG = "TRUE" *) reg b_meta, b_sync;

    // Debounce counters
    reg [31:0] count_a;
    reg [31:0] count_b;

    // Debounced encoder signals
    reg a_clean;
    reg b_clean;

    // Quadrature state tracking
    reg [1:0] previous_state;
    wire [1:0] next_state = {a_clean, b_clean};

    reg signed [2:0] transition;
    reg signed [2:0] position_count;

    // Quadrature transition decoding
    // Positive: 11 -> 01 -> 00 -> 10 -> 11
    // Negative: 11 -> 10 -> 00 -> 01 -> 11
    always @(*) begin
        transition = 3'sd0;

        case ({previous_state, next_state})
            4'b1101,
            4'b0100,
            4'b0010,
            4'b1011:
                transition = 3'sd1;

            4'b0111,
            4'b0001,
            4'b1000,
            4'b1110:
                transition = -3'sd1;

            default:
                transition = 3'sd0;
        endcase
    end

    // Synchronize asynchronous encoder inputs
    always @(posedge clk) begin
        if (rst) begin
            a_meta <= 1'b1;
            a_sync <= 1'b1;
            b_meta <= 1'b1;
            b_sync <= 1'b1;
        end
        else begin
            a_meta <= enc_a;
            a_sync <= a_meta;
            b_meta <= enc_b;
            b_sync <= b_meta;
        end
    end

    // Debouncing and quadrature decoding
    always @(posedge clk) begin
        if (rst) begin
            count_a        <= 32'd0;
            count_b        <= 32'd0;

            a_clean        <= 1'b1;
            b_clean        <= 1'b1;

            previous_state <= 2'b11;
            position_count <= 3'sd0;

            step_event     <= 1'b0;
            step_dir       <= 1'b0;
        end
        else begin
            step_event <= 1'b0;

            // Channel A debounce
            if (a_sync == a_clean)
                count_a <= 32'd0;
            else if (count_a >= DEBOUNCE_COUNT - 1) begin
                a_clean <= a_sync;
                count_a <= 32'd0;
            end
            else
                count_a <= count_a + 1'b1;

            // Channel B debounce
            if (b_sync == b_clean)
                count_b <= 32'd0;
            else if (count_b >= DEBOUNCE_COUNT - 1) begin
                b_clean <= b_sync;
                count_b <= 32'd0;
            end
            else
                count_b <= count_b + 1'b1;

            // Detect state transitions
            if (next_state != previous_state) begin
                previous_state <= next_state;

                if (transition == 3'sd1) begin
                    if (position_count == 3'sd3) begin
                        position_count <= 3'sd0;
                        step_event <= 1'b1;
                        step_dir <= 1'b1;
                    end
                    else begin
                        position_count <= position_count + 1'b1;
                    end
                end

                else if (transition == -3'sd1) begin
                    if (position_count == -3'sd3) begin
                        position_count <= 3'sd0;
                        step_event <= 1'b1;
                        step_dir <= 1'b0;
                    end
                    else begin
                        position_count <= position_count - 1'b1;
                    end
                end

                else begin
                    // Invalid transition: discard partial movement
                    position_count <= 3'sd0;
                end
            end
        end
    end

endmodule
