`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/10/20 15:36:17
// Design Name: 
// Module Name: multiplier
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module multiplier_A #(
        parameter signed [6:0] coefficient_power = 0,
        parameter signed [1:0] coefficient_sign = 0,
        parameter signed [24:0] remainder = 0,
        parameter signed [6:0] remainder_scale = 0,
        parameter signed [7:0] product_register_size = 0 // at most 36
    )(
        input wire w_clk_i,
        input wire w_reset_i,
        input wire signed [product_register_size - 1:0] w_multiplier,
        output wire signed [product_register_size - 1:0] w_final_product
    );
    
    localparam signed [7:0] UPPER_SIZE = ((product_register_size - 1) >>> 1) + 1;
    localparam signed [7:0] LOWER_SIZE = product_register_size - UPPER_SIZE;
    
    // Wires to store upper and lower component of multiplier
    wire signed [UPPER_SIZE - 1 : 0] w_upper_multiplier = w_multiplier[product_register_size - 1 : UPPER_SIZE];
    wire signed [LOWER_SIZE - 1 : 0] w_lower_multiplier = w_multiplier[LOWER_SIZE - 1 : 0];
    
    // Register to store the coefficient product                   
    reg signed [product_register_size - 1 : 0] r_coefficient_product;
    
    // Registers to store upper and lower  coefficient products
    reg signed [25 + UPPER_SIZE - 1 : 0] r_upper_product;
    reg signed [25 + LOWER_SIZE - 1 : 0] r_lower_product;
    
    // Wire to hold remainder product formed by upper_product and lower_product
    wire signed [25 + product_register_size - 1 : 0] w_remainder_product_scaled;
    
    // Wire to hold remaidner_product_unscaled, scaling remainder_product_scaled to original scale
    wire signed [product_register_size - 1 : 0] w_remainder_product_unscaled;
    
    always @(posedge w_clk_i or negedge  w_reset_i) begin
        if(!w_reset_i) begin
            r_upper_product <= 0;
            r_lower_product <= 0;
            r_coefficient_product <= 0;
        end
        else begin
            r_coefficient_product <= (w_multiplier <<< coefficient_power) * coefficient_sign;
            r_upper_product <= w_upper_multiplier * remainder;
            r_lower_product <= w_lower_multiplier * remainder;
        end
    end
    
    // Combine upper_product and lower_product to get remainder_product_scaled
    assign w_remainder_product_scaled = r_upper_product <<< UPPER_SIZE + r_lower_product;
    
    // Scale remainder_product_scaled to original scale
    assign w_remainder_product_unscaled = w_remainder_product_scaled >>> remainder_scale;
    
    // Add coefficient_product and remainder_product_unscaled to get final_product
    assign w_final_product = r_coefficient_product + w_remainder_product_unscaled;
endmodule
