`timescale 1ns / 1ps
`default_nettype none
module residue_checker_exact #(
    parameter WIDTH = 16,
    parameter TOLERANCE = 0
)(
    input  wire [WIDTH-1:0] A,
    input  wire [WIDTH-1:0] B,
    input  wire             Cin,
    input  wire [WIDTH-1:0] Sum_obs,
    input  wire             Cout_obs,
    output reg              alarm
);
    wire [WIDTH:0] sum_ref = {1'b0, A} + {1'b0, B} + {{WIDTH{1'b0}}, Cin};
    wire [WIDTH:0] sum_obs_full = {Cout_obs, Sum_obs};
    wire [WIDTH:0] diff = (sum_ref > sum_obs_full) ? (sum_ref - sum_obs_full) : (sum_obs_full - sum_ref);

    always @(*) begin
        if (diff > TOLERANCE) alarm = 1'b1;
        else alarm = 1'b0;
    end
endmodule
`default_nettype wire
