// CS M152A Lab 2
// Authors: Sneha Agarwal & Suhani Shukla
`timescale 1ns / 1ps

// Module to convert two's complement to sign-magnitude
module sign_magnitude_converter(
    input [11:0] D,
    output S,
    output [11:0] magnitude
);

    assign S = D[11];
    wire [11:0] abs_value = ~D + 1;
    
    assign magnitude = (D == 12'h800) ? 12'h7FF : (S ? abs_value : D);

endmodule

// Count leading zeros in magnitude
module leading_zero_counter(
    input [11:0] magnitude,
    output [3:0] leading_zeros
);

    // Count from MSB to LSB
    assign leading_zeros = 
        (magnitude[11]) ? 4'd0 :
        (magnitude[10]) ? 4'd1 :
        (magnitude[9])  ? 4'd2 :
        (magnitude[8])  ? 4'd3 :
        (magnitude[7])  ? 4'd4 :
        (magnitude[6])  ? 4'd5 :
        (magnitude[5])  ? 4'd6 :
        (magnitude[4])  ? 4'd7 :
        (magnitude[3])  ? 4'd8 :
        (magnitude[2])  ? 4'd9 :
        (magnitude[1])  ? 4'd10 :
        (magnitude[0])  ? 4'd11 : 4'd12;

endmodule

// Extract significand and round bit
module extract_significand_and_round(
    input [11:0] magnitude,
    input [3:0] leading_zeros,
    output [3:0] significand,
    output round_bit
);

    reg [3:0] sig;
    reg rnd;
    
    always @(*) begin
        case (leading_zeros)
            4'd0: begin  // No leading zeros (E=7)
                sig = magnitude[10:7];
                rnd = magnitude[6];
            end
            4'd1: begin  // 1 leading zero (E=7)
                sig = magnitude[10:7];
                rnd = magnitude[6];
            end
            4'd2: begin  // 2 leading zeros (E=6)
                sig = magnitude[9:6];
                rnd = magnitude[5];
            end
            4'd3: begin  // 3 leading zeros (E=5)
                sig = magnitude[8:5];
                rnd = magnitude[4];
            end
            4'd4: begin  // 4 leading zeros (E=4)
                sig = magnitude[7:4];
                rnd = magnitude[3];
            end
            4'd5: begin  // 5 leading zeros (E=3)
                sig = magnitude[6:3];
                rnd = magnitude[2];
            end
            4'd6: begin  // 6 leading zeros (E=2)
                sig = magnitude[5:2];
                rnd = magnitude[1];
            end
            4'd7: begin  // 7 leading zeros (E=1)
                sig = magnitude[4:1];
                rnd = magnitude[0];
            end
            default: begin  // 8+ leading zeros (E=0)
                sig = magnitude[3:0];
                rnd = 1'b0;
            end
        endcase
    end
    
    assign significand = sig;
    assign round_bit = rnd;

endmodule

// Module to encode magnitude into FP format
module fp_encoder(
    input [11:0] magnitude,
    output [2:0] exponent,
    output [3:0] significand,
    output round_bit
);

    wire [3:0] leading_zeros;
    
    leading_zero_counter lzc(
        .magnitude(magnitude),
        .leading_zeros(leading_zeros)
    );
    
    // Exponent based on leading zeros
    assign exponent = (leading_zeros >= 8) ? 3'd0 :
                     (leading_zeros == 7) ? 3'd1 :
                     (leading_zeros == 6) ? 3'd2 :
                     (leading_zeros == 5) ? 3'd3 :
                     (leading_zeros == 4) ? 3'd4 :
                     (leading_zeros == 3) ? 3'd5 :
                     (leading_zeros == 2) ? 3'd6 : 3'd7;
    
    wire [7:0] shifted_bits;
    wire round_bit_temp;
    
    extract_significand_and_round ext(
        .magnitude(magnitude),
        .leading_zeros(leading_zeros),
        .significand(significand),
        .round_bit(round_bit_temp)
    );
    
    assign round_bit = round_bit_temp;

endmodule

// Rounding module
module rounder(
    input [2:0] exp_in,
    input [3:0] sig_in,
    input round_bit,
    output [2:0] exp_out,
    output [3:0] sig_out
);

    wire [4:0] sig_rounded = sig_in + round_bit;
    wire overflow = sig_rounded[4];
    
    // If overflow occurs, shift right and increment exponent
    wire [3:0] sig_shifted = sig_rounded[4:1];
    wire [3:0] exp_incremented = exp_in + 1;
    
    // Check if exponent overflow (exp > 7)
    wire exp_overflow = overflow && (exp_incremented > 4'd7);
    
    // Output assignments
    assign sig_out = exp_overflow ? 4'b1111 :
                     overflow ? sig_shifted :
                     sig_rounded[3:0];
    
    assign exp_out = exp_overflow ? 3'd7 :
                     overflow ? exp_incremented[2:0] :
                     exp_in;

endmodule

// Top-level module for Floating Point Conversion
module fpcvt(
    input [11:0] D,
    output S,
    output [2:0] E,
    output [3:0] F
);

    // Internal signals
    wire [11:0] magnitude;
    wire [2:0] exp_raw;
    wire [3:0] sig_raw;
    wire round_bit;
    
    // Step 1: Convert to sign-magnitude
    sign_magnitude_converter smc(
        .D(D),
        .S(S),
        .magnitude(magnitude)
    );
    
    // Step 2: Calculate exponent and significand
    fp_encoder encoder(
        .magnitude(magnitude),
        .exponent(exp_raw),
        .significand(sig_raw),
        .round_bit(round_bit)
    );
    
    // Step 3: Rounding
    rounder rnd(
        .exp_in(exp_raw),
        .sig_in(sig_raw),
        .round_bit(round_bit),
        .exp_out(E),
        .sig_out(F)
    );

endmodule