`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/06 20:27:43
// Design Name: 
// Module Name: red_pitaya_dsp_tube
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


module red_pitaya_dsp_tube(
        input wire clk_i,
        input wire reset_i,
        input wire signed [13:0] dsp_i,
        output wire signed [13:0] dsp_o
    );
    
    biquad_section #(
        .B_coefficient_size(7),
        .B0(0),
        .B1(42),
        .B2(42),
        .B_product_register_size(21),
        .A_coefficient_size(17),
        .A1(-63152),
        .A2(30467),
        .A_product_register_size(47),
        .u_register_size(30),
        .scale(15)
    ) test_section (
        .w_clk_i(clk_i),
        .w_reset_i(reset_i),
        .w_x_i(dsp_i),
        .w_y_o(dsp_o)
    );
endmodule
