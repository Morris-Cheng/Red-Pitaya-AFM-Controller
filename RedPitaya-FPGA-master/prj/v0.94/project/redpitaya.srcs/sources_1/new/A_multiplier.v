`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/25 15:58:52
// Design Name: 
// Module Name: A_multiplier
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


module A_multiplier #(
        parameter signed [2:0] base_2_coefficient_sign  = 0,
        parameter        [3:0] base_2_coefficient_power = 0,
        parameter        [6:0] remainder_size           = 0,
        parameter signed [6:0] remainder                = 0,
        parameter        [6:0] remainder_scale          = 0,
        parameter        [6:0] multiplier_size          = 0,
        parameter signed [6:0] final_product_size       = 0
    )(
        input  wire                                   w_clk_i,
        input  wire                                   w_reset_i,
        input  wire signed [multiplier_size - 1:0]    w_multiplier,
        output wire signed [final_product_size - 1:0] w_product
    );
    
    reg  signed [multiplier_size + base_2_coefficient_power:0]             r_base_2_product;
    reg  signed [multiplier_size + remainder_size - 1:0]                   r_remainder_product;
    wire signed [multiplier_size + remainder_size - multiplier_size - 1:0] w_scaled_remainder_product;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            r_base_2_product <= 0;
            r_remainder_product <= 0;
        end
        else begin
            r_base_2_product <= base_2_coefficient_sign * (w_multiplier <<< base_2_coefficient_power);
            r_remainder_product <= w_multiplier * remainder;
        end
    end
    
    assign scaled_remainder_product = r_remainder_product >>> remainder_scale;
    assign w_product = r_base_2_product + scaled_remainder_product;
endmodule
