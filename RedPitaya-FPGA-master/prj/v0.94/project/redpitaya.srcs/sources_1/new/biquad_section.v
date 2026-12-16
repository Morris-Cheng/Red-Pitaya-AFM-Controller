`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/14 10:46:55
// Design Name: 
// Module Name: biquad_section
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


module biquad_section #(
        parameter signed [6:0] B_coefficient_size                           = 0,
        parameter signed [B_coefficient_size - 1:0] B0                      = 0,
        parameter signed [B_coefficient_size - 1:0] B1                      = 0,
        parameter signed [B_coefficient_size - 1:0] B2                      = 0,
        parameter signed [6:0]                      B_product_register_size = 0,
        parameter signed [6:0]                      A_coefficient_size      = 0,
        parameter signed [A_coefficient_size - 1:0] A1                      = 0,
        parameter signed [A_coefficient_size - 1:0] A2 = 0,
        parameter signed [6:0]                      A_product_register_size = 0,
        parameter signed [6:0]                      u_register_size         = 0,
        parameter signed [6:0]                      scale = 0
    )(
        input  wire               w_clk_i,
        input  wire               w_reset_i,
        input  wire signed [13:0] w_x_i,     // x[n]
        output wire signed [13:0] w_y_o      // y[n]
    );
    
    // Delay registers
    reg  signed [13:0]                  r_x_z1;
    reg  signed [13:0]                  r_x_z2;
    wire signed [u_register_size - 1:0] w_u_z1;
    reg  signed [u_register_size - 1:0] r_u_z2;
    
    // Product registers
    reg  signed [B_product_register_size - 1:0] r_B0_product;
    reg  signed [B_product_register_size - 1:0] r_B1_product;
    reg  signed [B_product_register_size - 1:0] r_B2_product;
    wire signed [A_product_register_size - 1:0] w_A1_scaled_product;
    wire signed [A_product_register_size - 1:0] w_A2_scaled_product;
    
    // Scaled A product register
    wire signed [A_product_register_size - scale - 1:0] w_A1_product;
    wire signed [A_product_register_size - scale - 1:0] w_A2_product;
    
    // Raw product sum
    wire signed [u_register_size - 1:0] w_u_z0;
    reg  signed [u_register_size - scale - 1:0] r_u_z0_scaled;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            // reset all registers
            r_x_z1 <= 0;
            r_x_z2 <= 0;
            r_u_z2 <= 0;
            
            r_B0_product <= 0;
            r_B1_product <= 0;
            r_B2_product <= 0;
        end
        else begin
            // Calculate products (pipelined)
            r_B0_product <= B0 * w_x_i;
            r_B1_product <= B1 * r_x_z1;
            r_B2_product <= B2 * r_x_z2;
            
            // Update registers
            r_x_z1 <= w_x_i;
            r_x_z2 <= r_x_z1;
            r_u_z2 <= w_u_z1;
            
            // pipeline final scaling
            r_u_z0_scaled <= w_u_z0 >>> scale;
        end
    end
    
    wire        [16:0]                       w_u_z1_low;
    wire signed [u_register_size - 17 - 1:0] w_u_z1_high;
    
    // KEEP LOW TO 17 BITS
    assign w_u_z1_low = w_u_z1[16:0];
    assign w_u_z1_high = w_u_z1[u_register_size - 1:17];
    
    A_multiplier #(
        .register_high_size(u_register_size - 17),
        .register_low_size(17), // KEEP INPUT SIZE TO 17 BITS
        .multiplier_size(A_coefficient_size),
        .product_register_size(A_product_register_size)
    ) A1_multiplier (
        .w_clk_i(w_clk_i),
        .w_reset_i(w_reset_i),
        .w_input_high(w_u_z1_high),
        .w_input_low(w_u_z1_low),
        .w_multiplier(A1),
        .w_product(w_A1_scaled_product)
    );
    
    wire        [16:0]                       w_u_z2_low;
    wire signed [u_register_size - 17 - 1:0] w_u_z2_high;
    
    // KEEP LOW TO 17 BITS
    assign w_u_z2_low = r_u_z2[16:0];
    assign w_u_z2_high = r_u_z2[u_register_size - 1:17];
    
    A_multiplier #(
        .register_high_size(u_register_size - 17),
        .register_low_size(17), // KEEP INPUT SIZE TO 17 BITS
        .multiplier_size(A_coefficient_size),
        .product_register_size(A_product_register_size)
    ) A2_multiplier (
        .w_clk_i(w_clk_i),
        .w_reset_i(w_reset_i),
        .w_input_high(w_u_z2_high),
        .w_input_low(w_u_z2_low),
        .w_multiplier(A2),
        .w_product(w_A2_scaled_product)
    );
    
    // Scaling A product registers to original scale
    saturation #(
        .input_length(A_product_register_size - scale),
        .output_length(A_product_register_size - scale)
    ) w_A1_product_saturation (
        .w_input_value(w_A1_scaled_product >>> scale),
        .w_output_value(w_A1_product)
    );
    
    saturation #(
        .input_length(A_product_register_size - scale),
        .output_length(A_product_register_size - scale)
    ) w_A2_product_saturation (
        .w_input_value(w_A2_scaled_product >>> scale),
        .w_output_value(w_A2_product)
    );
    
    // Calculating u[n] term
    assign w_u_z0 = r_B0_product + r_B1_product + r_B2_product - w_A1_product - w_A2_product;
    
    // Update delay register
    assign w_u_z1 = w_u_z0;
    
    // Saturating and scaling w_u_z0 back to original scale for output
    saturation #(
        .input_length(u_register_size - scale),
        .output_length(14)
    ) w_y_0_saturation (
        .w_input_value(r_u_z0_scaled),
        .w_output_value(w_y_o)
    );
endmodule