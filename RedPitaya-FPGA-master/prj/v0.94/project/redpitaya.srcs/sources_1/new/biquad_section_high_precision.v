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


module biquad_section_high_precision #(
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
    
    // Calculating u[n] size
    localparam [6:0] u_register_size = A_product_register_size - scale;
    
    // Delay registers
    reg  signed [13:0]                  r_x_z1;
    reg  signed [13:0]                  r_x_z2;
    wire signed [u_register_size - 1:0] w_u_z1;
    reg  signed [u_register_size - 1:0] r_u_z2;
    
    // Product registers
    reg signed [B_product_register_size - 1:0] r_B0_product;
    reg signed [B_product_register_size - 1:0] r_B1_product;
    reg signed [B_product_register_size - 1:0] r_B2_product;
    reg signed [A_product_register_size - 1:0] r_A1_product_scaled;
    reg signed [A_product_register_size - 1:0] r_A2_product_scaled;
    
    wire signed [A_product_register_size - scale - 1:0] w_A1_product;
    wire signed [A_product_register_size - scale - 1:0] w_A2_product;
    
    reg signed [u_register_size - 1:0] B_sum;
    reg signed [u_register_size - 1:0] A_sum;
    
    // Raw product sum
    reg signed [u_register_size - 1:0]         r_u_z0_scaled;
    reg signed [u_register_size - scale - 1:0] r_u_z0;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            // reset all registers
            r_x_z1 <= 0;
            r_x_z2 <= 0;
            r_u_z2 <= 0;
            
            r_B0_product <= 0;
            r_B1_product <= 0;
            r_B2_product <= 0;
            r_A1_product_scaled <= 0;
            r_A2_product_scaled <= 0;
            
            B_sum <= 0;
            A_sum <= 0;
        end
        else begin
            // only update registers when filter_enable is high  
            if(w_filter_enable) begin
                // Calculate products (pipelined)
                r_B0_product <= B0 * w_x_i;
                r_B1_product <= B1 * r_x_z1;
                r_B2_product <= B2 * r_x_z2;
                r_A1_product_scaled <= A1 * w_u_z1;
                r_A2_product_scaled <= A2 * r_u_z2;
                
                // Update registers
                r_x_z1 <= w_x_i;
                r_x_z2 <= r_x_z1;
                r_u_z2 <= w_u_z1;
            end
            
            // Calculating u[n] term
            B_sum <= r_B0_product + r_B1_product + r_B2_product;
            A_sum <= w_A1_product + w_A2_product;
            
            r_u_z0_scaled <= B_sum - A_sum;
            
            r_u_z0 <= r_u_z0_scaled >>> scale;
        end
    end
    
    assign w_A1_product = r_A1_product_scaled >>> scale;
    assign w_A2_product = r_A2_product_scaled >>> scale;
    
    // Saturating and scaling r_u_z0 back to original scale for output
    saturation #(
        .input_length(u_register_size - scale),
        .output_length(14)
    ) w_y_0_saturation (
        .w_input_value(r_u_z0),
        .w_output_value(w_y_o)
    );
    
    // Update delay register
    assign w_u_z1 = r_u_z0_scaled;
endmodule