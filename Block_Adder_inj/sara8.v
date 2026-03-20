`timescale 1ns / 1ps
// -----------------------------
// Clean 8-bit SARA (unchanged)
// -----------------------------
module sara8(
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    input        MODE,          // 0 = accurate, 1 = approximate
    output [7:0] Sum,
    output       Cout_true,
    output       Cout_pred
);

    wire [8:0] carry;      // 9 bits to include final carry-out
    wire [7:0] gen_sum;

    assign carry[0] = Cin;

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : SARA_BITS
            if (i < 2) begin
                // Approximate region (lower 2 bits)
                assign gen_sum[i] = A[i] ^ B[i] ^ (MODE ? 1'b0 : carry[i]);
                assign carry[i+1] = (MODE ? (A[i] & B[i]) :
                                     ((A[i] & B[i]) | (A[i] & carry[i]) | (B[i] & carry[i])));
            end else begin
                // Accurate region
                assign gen_sum[i] = A[i] ^ B[i] ^ carry[i];
                assign carry[i+1] = (A[i] & B[i]) | (A[i] & carry[i]) | (B[i] & carry[i]);
            end
        end
    endgenerate

    assign Sum = gen_sum;
    assign Cout_true = carry[8];  // final carry
    assign Cout_pred = carry[2];  // predicted carry from approx region

endmodule