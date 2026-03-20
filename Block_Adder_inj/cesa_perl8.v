`timescale 1ns / 1ps
module cesa_perl8(
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    input        MODE,
    output [7:0] Sum,
    output       Cout_true
);
    wire [8:0] carry;
    wire [7:0] gen_sum;
    wire [7:0] g = A & B;
    wire [7:0] p = A ^ B;
    assign carry[0] = Cin;
    genvar i;

    // PERL style estimator (toy): majority of (g[i], p[i]&g[i-1], p[i]&p[i-1]&Cin)
    wire [7:0] est;
    generate
        for (i=0;i<8;i=i+1) begin : PERL_EST
            if (i==0) assign est[i] = g[0];
            else begin
                wire a = g[i];
                wire b = p[i] & g[i-1];
                wire c = p[i] & p[i-1] & Cin;
                assign est[i] = (a & b) | (b & c) | (a & c);
            end
        end
    endgenerate

    generate
        for (i=0;i<8;i=i+1) begin : PERL_SUMS
            wire x = p[i];
            wire used_cin = (MODE ? est[i] : carry[i]);
            assign gen_sum[i] = x ^ used_cin;
            assign carry[i+1] = (A[i]&B[i]) | (A[i]&carry[i]) | (B[i]&carry[i]);
        end
    endgenerate

    assign Sum = gen_sum;
    assign Cout_true = carry[8];
endmodule
