`timescale 1ns / 1ps
module fa_tampered_table2(
    input  wire A,
    input  wire B,
    input  wire Cin,
    input  wire INJECT,   // enable Trojan
    output wire S_t,      // tampered SUM
    output wire Cout      // original carry (untouched)
);

    // Tampered SUM: force 1 when Trojan active
    assign S_t = INJECT ? 1'b1 : (A ^ B ^ Cin);

    // Carry remains unaltered
    assign Cout = (A & B) | (A & Cin) | (B & Cin);

endmodule
