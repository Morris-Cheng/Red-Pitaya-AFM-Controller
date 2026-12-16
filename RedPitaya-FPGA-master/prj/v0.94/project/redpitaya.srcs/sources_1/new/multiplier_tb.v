`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/11/17 17:00:20
// Design Name: 
// Module Name: multiplier_tb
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


module multiplier_tb();
    // Global clock
    reg adc_clk = 0;
    always #5 adc_clk = ~adc_clk;
    
    reg reset = 1;
    
    reg signed [35:0] r_u_z1 = 1234567890;
    wire signed [35:0] w_A1_product;
    
    multiplier_A #(
        .coefficient_power(1),
        .coefficient_sign(-1),
        .remainder(763281),
        .remainder_scale(30),
        .product_register_size(36)
    ) multiplier_A1 (
        .w_clk_i(adc_clk),
        .w_reset_i(reset),
        .w_multiplier(r_u_z1),
        .w_final_product(w_A1_product)
    );
    
    initial begin
        @(posedge adc_clk);
        reset <= 0;
        @(posedge adc_clk);
        reset <= 1;
        @(posedge adc_clk);
        #200;
        $finish;
    end
endmodule
