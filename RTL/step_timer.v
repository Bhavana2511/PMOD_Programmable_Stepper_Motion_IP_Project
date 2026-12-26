`timescale 1ns / 1ps

module step_timer (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire [31:0] period,
    output reg         tick
);

    reg [31:0] count;

    // Generates a one-clock-wide tick every 'period' clock cycles.
    // The counter restarts cleanly whenever disabled.
    always @(posedge clk) begin
        if (rst || !en || period == 0) begin
            count <= 32'd0;
            tick  <= 1'b0;
        end else if (count >= period - 1'b1) begin
            count <= 32'd0;
            tick  <= 1'b1;
        end else begin
            count <= count + 1'b1;
            tick  <= 1'b0;
        end
    end

endmodule
