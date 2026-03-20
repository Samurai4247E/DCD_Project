`timescale 1ns / 1ps
module cesa8_inj(
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    input        MODE,
    input        INJECT,
    input  [7:0] INJ_MASK,
    output [7:0] Sum_out,
    output       Cout_true
);
    wire [8:0] carry;
    wire [7:0] gen_sum;
    wire [7:0] g;
    wire [7:0] p;
    assign carry[0] = Cin;
    genvar i;
    generate
        for (i=0;i<8;i=i+1) begin : GP_INJ
            assign g[i] = A[i] & B[i];
            assign p[i] = A[i] ^ B[i];
        end
    endgenerate

    wire [7:0] carry_est;
    assign carry_est[0] = Cin;
    generate
        for (i=0;i<7;i=i+1) begin : EST_LOOP_INJ
            assign carry_est[i+1] = g[i] | (p[i] & (i==0 ? 1'b0 : g[i-1]));
        end
    endgenerate

    generate
        for (i=0;i<8;i=i+1) begin : SUMS_INJ
            wire x_clean = p[i];
            wire trigger = INJECT & INJ_MASK[i] & (~x_clean);
            wire x_tampered = x_clean | trigger;
            wire used_cin = (MODE ? carry_est[i] : carry[i]);
            assign gen_sum[i] = x_tampered ^ used_cin;
            assign carry[i+1] = (A[i]&B[i]) | (A[i]&carry[i]) | (B[i]&carry[i]);
        end
    endgenerate

    assign Sum_out = gen_sum;
    assign Cout_true = carry[8];
endmodule
