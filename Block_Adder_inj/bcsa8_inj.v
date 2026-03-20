`timescale 1ns / 1ps
module bcsa8_inj(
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
    assign carry[0] = Cin;

    genvar i;
    generate
        for(i=0;i<8;i=i+1) begin : BC_INJ_BITS
            wire x_clean = A[i] ^ B[i];
            wire trigger = INJECT & INJ_MASK[i] & (~x_clean); // (A==B)
            wire x_tampered = x_clean | trigger;
            if (i < 4) begin
                wire local_cin = (MODE ? 1'b0 : carry[i]);
                assign gen_sum[i] = x_tampered ^ local_cin;
                assign carry[i+1] = (MODE ? (A[i]&B[i]) :
                                     ((A[i]&B[i]) | (A[i]&local_cin) | (B[i]&local_cin)));
            end else begin
                assign gen_sum[i] = x_tampered ^ carry[i];
                assign carry[i+1] = (A[i]&B[i]) | (A[i]&carry[i]) | (B[i]&carry[i]);
            end
        end
    endgenerate

    assign Sum_out = gen_sum;
    assign Cout_true = carry[8];
endmodule
