`timescale 1ns / 1ps
`default_nettype none
module defense_wrapper_prod_prob #(
    parameter WIDTH = 16,
    parameter PROB_THRESH = 77
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire [WIDTH-1:0]     A,
    input  wire [WIDTH-1:0]     B,
    input  wire                 Cin,
    input  wire                 MODE,
    output wire [WIDTH-1:0]     Sum_obs,
    output wire                 Cout_obs,
    output wire                 alarm,
    // lab-only debug output
    output wire                 trojan_active_dbg
);
    wire trojan_active_internal;

    sara16_trojan_prob #(.WIDTH(WIDTH), .PROB_THRESH(PROB_THRESH)) dut (
        .clk(clk), .rst_n(rst_n),
        .A(A), .B(B), .Cin(Cin), .MODE(MODE),
        .Sum_obs(Sum_obs), .Cout_obs(Cout_obs),
        .trojan_active_out(trojan_active_internal)
    );

    assign trojan_active_dbg = trojan_active_internal;

    residue_checker_exact #(.WIDTH(WIDTH), .TOLERANCE(0)) checker (
        .A(A), .B(B), .Cin(Cin),
        .Sum_obs(Sum_obs), .Cout_obs(Cout_obs),
        .alarm(alarm)
    );

endmodule
`default_nettype wire
