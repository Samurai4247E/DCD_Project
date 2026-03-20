`timescale 1ns / 1ps
`default_nettype none
// 16-bit adder with probabilistic Trojan activity.
// Trojan enables with probability ~ PROB_THRESH/256 each cycle (via an 8-bit LFSR).
// Payload only fires when (trigger_mask matches) AND (random enable).
module sara16_trojan_prob #(
    parameter WIDTH = 16,
    parameter PROB_THRESH = 77    // 0..255 ; higher -> more frequent activation (77 ? 30%)
)(
    input  wire                 clk,    // clock for internal LFSR
    input  wire                 rst_n,  // async active-low reset
    input  wire [WIDTH-1:0]     A,
    input  wire [WIDTH-1:0]     B,
    input  wire                 Cin,
    input  wire                 MODE,   // unused here (kept for compatibility)
    output wire [WIDTH-1:0]     Sum_obs,
    output wire                 Cout_obs,
    output wire                 trojan_active_out // lab-only probe: 1 when trojan payload enabled this cycle
);

    // exact sum
    wire [WIDTH:0] exact_sum = {1'b0, A} + {1'b0, B} + {{(WIDTH){1'b0}}, Cin};

    // trigger condition: require masked equality on certain bits to reduce noise
    // choose a mask (for demo use low byte equality; change mask to tune frequency)
    localparam [WIDTH-1:0] TRIG_MASK = { { (WIDTH-8){1'b0} }, 8'hFF }; // low byte must match
    wire trigger_masked = ~|((A ^ B) & TRIG_MASK); // true when masked bits are equal

    // --- 8-bit LFSR (non-zero seed) ---
    reg [7:0] lfsr;
    wire lfsr_feedback = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3]; // taps for poly x^8 + x^6 + x^5 + x^4 + 1
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            lfsr <= 8'hA5; // non-zero seed
        end else begin
            lfsr <= {lfsr[6:0], lfsr_feedback};
        end
    end

    // probabilistic enable: compare LFSR low byte with threshold
    wire rand_enable = (lfsr < PROB_THRESH); // roughly PROB_THRESH/256 probability

    // trojan active when both random enable and trigger condition true
    wire trojan_active = rand_enable & trigger_masked;

    // payload: when trojan_active, tamper top 3 MSB bits (invert them), otherwise exact
    genvar i;
    wire [WIDTH-1:0] tampered_sum;
    generate
        for (i = 0; i < WIDTH; i = i + 1) begin : TAMP_LOOP
            if (i >= WIDTH-3) begin
                // top 3 bits (15,14,13) are inverted when trojan_active
                assign tampered_sum[i] = trojan_active ? ~exact_sum[i] : exact_sum[i];
            end else begin
                assign tampered_sum[i] = exact_sum[i];
            end
        end
    endgenerate

    assign Sum_obs = tampered_sum;
    assign Cout_obs = exact_sum[WIDTH];
    assign trojan_active_out = trojan_active;

endmodule
`default_nettype wire
