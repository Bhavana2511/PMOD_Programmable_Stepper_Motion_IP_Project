`timescale 1ns / 1ps

module phase_seq (
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    input  wire       tick,
    input  wire       dir,
    output reg  [3:0] coil
);

    reg [1:0] index;

    // Two-phase-on full-step sequence for a four-input bipolar driver.
    // Forward: 1100 -> 0110 -> 0011 -> 1001 -> repeat.
    // Reverse: 1001 -> 0011 -> 0110 -> 1100 -> repeat.
    // Physical coil order must be checked against the PmodSTEP connector.
    always @(posedge clk) begin
        if (rst || !en) begin
            index <= 2'd0;
            coil  <= 4'b0000;
        end else if (tick) begin
            if (dir) begin
                case (index)
                    2'd0: begin coil <= 4'b1100; index <= 2'd1; end
                    2'd1: begin coil <= 4'b0110; index <= 2'd2; end
                    2'd2: begin coil <= 4'b0011; index <= 2'd3; end
                    2'd3: begin coil <= 4'b1001; index <= 2'd0; end
                endcase
            end else begin
                case (index)
                    2'd0: begin coil <= 4'b1001; index <= 2'd3; end
                    2'd1: begin coil <= 4'b1100; index <= 2'd0; end
                    2'd2: begin coil <= 4'b0110; index <= 2'd1; end
                    2'd3: begin coil <= 4'b0011; index <= 2'd2; end
                endcase
            end
        end
    end

endmodule
