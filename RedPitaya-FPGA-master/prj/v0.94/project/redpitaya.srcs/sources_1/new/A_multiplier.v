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
        parameter [6:0] register_high_size   = 0,
        parameter [6:0] register_low_size   = 0,
        parameter [6:0] multiplier_size       = 0,
        parameter [6:0] product_register_size = 0
    )(
        input  wire                                      w_clk_i,
        input  wire                                      w_reset_i,
        input  wire signed [register_high_size - 1:0]    w_input_high,
        input  wire        [register_low_size - 1:0]     w_input_low,
        input  wire signed [multiplier_size - 1:0]       w_multiplier,
        output wire signed [product_register_size - 1:0] w_product
    );
    
    // Registers storing the products from the high and low sections
    reg signed [register_high_size + multiplier_size - 1:0] r_input_high_product;
    reg signed [register_low_size + multiplier_size:0]      r_input_low_product;
    
    wire signed [product_register_size - 1:0] w_input_high_appended;
    wire signed [product_register_size - 1:0] w_input_low_appended;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            r_input_high_product <= 0;
            r_input_low_product <= 0;
        end
        else begin
            r_input_high_product <= w_input_high * w_multiplier;
            // appending 1'b0 so w_input_low is read as a positive signed value
            // $signed is used to turn the multiplication into a signed operation
            r_input_low_product <= $signed({1'b0, w_input_low}) * w_multiplier;
            
            // adding the two sections to get the final output product (pipelined)
            
        end
    end
    
    // padding w_input_high with zeros at the back
    assign w_input_high_appended = {r_input_high_product, {register_low_size{1'b0}}};
    
    // assigning w_input_low to w_low_section_padded, verilog handles sign extension padding
    assign w_input_low_appended = r_input_low_product;
    
    assign w_product = w_input_high_appended + w_input_low_appended;
endmodule
