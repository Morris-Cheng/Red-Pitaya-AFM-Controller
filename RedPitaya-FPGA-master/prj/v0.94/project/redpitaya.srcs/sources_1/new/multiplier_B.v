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


module B_multiplier #(
        parameter [6:0] register_size         = 0,
        parameter [6:0] multiplier_size       = 0,
        parameter [6:0] product_register_size = 0
    )(
        input  wire                                      w_clk_i,
        input  wire                                      w_reset_i,
        input  wire signed [register_size - 1:0]         w_input,
        input  wire signed [multiplier_size - 1:0]       w_multiplier,
        output reg  signed [product_register_size - 1:0] r_product
    );
    
    reg signed [product_register_size - 1:0] r_product_register_temp;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            r_product_register_temp <= 0;
            r_product <= 0;
        end
        else begin
            r_product_register_temp <= w_input * w_multiplier;
            r_product <= r_product_register_temp;
        end
    end
endmodule
