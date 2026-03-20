`timescale 1ns / 1ps
module bcsa_eru8(
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    input        MODE,       // 1 = approximate
    output [7:0] Sum,
    output       Cout_true
);
    wire [8:0] carry;
    wire [7:0] gen_sum;
    assign carry[0] = Cin;

    genvar i;
    generate
        for (i=0;i<8;i=i+1) begin : ERU_BITS
            wire x = A[i] ^ B[i];
            if (i < 3) begin
                // ERU: 3-bit approximate LSBs
                wire local_cin = (MODE ? 1'b0 : carry[i]);
                assign gen_sum[i] = x ^ local_cin;
                assign carry[i+1] = (MODE ? (A[i]&B[i]) :
                                     ((A[i]&B[i]) | (A[i]&carry[i]) | (B[i]&carry[i])));
            end else begin
                assign gen_sum[i] = x ^ carry[i];
                assign carry[i+1] = (A[i]&B[i]) | (A[i]&carry[i]) | (B[i]&carry[i]);
            end
        end
    endgenerate

    assign Sum = gen_sum;
    assign Cout_true = carry[8];
endmodule
