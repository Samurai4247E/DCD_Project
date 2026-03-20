`timescale 1ns / 1ps
// -------------------------------------------------
// 8-bit SARA with in-datapath HTH tampered XORs
// (drop-in replacement for your existing sara8_inj)
// -------------------------------------------------
module sara8_inj(
    input  [7:0] A,
    input  [7:0] B,
    input        Cin,
    input        MODE,
    input        INJECT,         // global enable for Trojan activity
    input  [7:0] INJ_MASK,       // bit mask: 1 = insert HTH at that bit
    output [7:0] Sum_out,
    output       Cout_true,
    output       Cout_pred
);

    // We'll implement the SARA bitwise, but each 1-bit FA's SUM computation
    // uses a tampered XOR as per the paper while carry generation uses the
    // untampered XOR (so carry chain is unmodified).

    wire [8:0] carry;
    wire [7:0] gen_sum;
    assign carry[0] = Cin;

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : SARA_TAMP
            // For SARA approximate bits, same "ignore carry in sum when MODE==1" behavior.
            // We'll compute an untampered x = A ^ B for carry calculation, and a tampered x_t for sum.
            wire x_clean = A[i] ^ B[i];         // untampered XOR -- used by carry logic
            wire trigger_cond;                  // trigger = (A == B) & INJECT & INJ_MASK[i]
            wire x_tampered;                    // tampered XOR output used for sum path
            wire local_cin_for_sum;             // effective Cin for sum in approx bits

            assign trigger_cond = INJECT & INJ_MASK[i] & (~x_clean); // ~x_clean == (A==B)
            // tampered XOR: if trigger_cond active, force the XOR output high (1),
            // otherwise propagate the original XOR value.
            assign x_tampered = x_clean | trigger_cond; // x' = x OR (A==B & INJECT & INJ_MASK[i])

            if (i < 2) begin
                // Approximate region behaviour:
                // sum uses x_tampered ^ (MODE ? 0 : carry[i])
                assign local_cin_for_sum = (MODE ? 1'b0 : carry[i]); // same as original SARA
                assign gen_sum[i] = x_tampered ^ local_cin_for_sum; // tampered XOR used here
                // carry uses x_clean to preserve carry chain:
                assign carry[i+1] = (MODE ? (A[i] & B[i]) :
                                     ((A[i] & B[i]) | (A[i] & local_cin_for_sum) | (B[i] & local_cin_for_sum)));
                // Note: carry expression above is kept same as original SARA (uses local_cin_for_sum)
                // Using x_clean based form is equivalent; kept this form to match original code structure.
            end else begin
                // Accurate region: full adder accurate behavior, but sum uses tampered XOR if enabled
                assign gen_sum[i] = x_tampered ^ carry[i];
                // carry uses x_clean to avoid tampering carry chain:
                assign carry[i+1] = (A[i] & B[i]) | (x_clean & carry[i]);
                // alternative form (equivalent): (A & B) | (A & carry) | (B & carry)
            end
        end
    endgenerate

    assign Sum_out = gen_sum;
    assign Cout_true = carry[8];
    assign Cout_pred = carry[2];

endmodule