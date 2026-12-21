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
        parameter        [6:0]                      B_coefficient_size      = 0,
        parameter signed [B_coefficient_size - 1:0] B0                      = 0,
        parameter signed [B_coefficient_size - 1:0] B1                      = 0,
        parameter signed [B_coefficient_size - 1:0] B2                      = 0,
        parameter        [6:0]                      B_product_register_size = 0,
        
        parameter        [6:0]                      A_coefficient_size      = 0,
        parameter signed [A_coefficient_size - 1:0] A1                      = 0,
        parameter signed [A_coefficient_size - 1:0] A2                      = 0,
        parameter        [6:0]                      A_product_register_size = 0,
        
        parameter        [6:0]                      scale                   = 0
    )(
        input  wire               w_clk_i,
        input  wire               w_reset_i,
        input  wire signed [13:0] w_x_i,     // x[n]
        input  wire               w_filter_enable,
        output wire signed [13:0] w_y_o      // y[n]
    );
    
    // Delay registers
    reg  signed [13:0] r_x_z1;
    reg  signed [13:0] r_x_z2;
    wire signed [13:0] w_y_z1;
    reg  signed [13:0] r_y_z2;
    
    // Product registers
    reg signed [B_product_register_size - 1:0] r_B0_product;
    reg signed [B_product_register_size - 1:0] r_B1_product;
    reg signed [B_product_register_size - 1:0] r_B2_product;
    reg signed [A_product_register_size - 1:0] r_A1_product;
    reg signed [A_product_register_size - 1:0] r_A2_product;
    
    // Raw product sum
    reg signed [A_product_register_size - 1:0]         r_y_z0_scaled;
    reg signed [A_product_register_size - scale - 1:0] r_y_z0;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            // reset all registers
            r_x_z1 <= 0;
            r_x_z2 <= 0;
            r_y_z2 <= 0;
            
            r_B0_product <= 0;
            r_B1_product <= 0;
            r_B2_product <= 0;
            r_A1_product <= 0;
            r_A2_product <= 0;
            
            r_y_z0_scaled <= 0;
            r_y_z0 <= 0;
        end
        if(w_filter_enable) begin
            // only update registers when filter_enable is high
            
            // Calculate products (pipelined)
            r_B0_product <= B0 * w_x_i;
            r_B1_product <= B1 * r_x_z1;
            r_B2_product <= B2 * r_x_z2;
            r_A1_product <= A1 * w_y_z1;
            r_A2_product <= A2 * r_y_z2;
            
            // Update registers
            r_x_z1 <= w_x_i;
            r_x_z2 <= r_x_z1;
            r_y_z2 <= w_y_z1;
        end
        // Calculating y[n] term
        r_y_z0_scaled <= r_B0_product + r_B1_product + r_B2_product - r_A1_product - r_A2_product;
        r_y_z0 <= r_y_z0_scaled >>> scale;
    end
    
    // Saturating and scaling w_u_z0 back to original scale for output
    saturation #(
        .input_length(A_product_register_size - scale),
        .output_length(14)
    ) w_y_0_saturation (
        .w_input_value(r_y_z0),
        .w_output_value(w_y_o)
    );
    
    // Update delay register
    assign w_y_z1 = w_y_o;
endmodule