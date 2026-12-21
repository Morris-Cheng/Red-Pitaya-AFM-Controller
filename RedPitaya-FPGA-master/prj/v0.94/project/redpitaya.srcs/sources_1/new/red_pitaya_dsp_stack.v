`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/07/06 20:27:43
// Design Name: 
// Module Name: red_pitaya_dsp_stack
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


module red_pitaya_dsp_stack (
        input  wire               w_clk_i,
        input  wire               w_reset_i,
        input  wire signed [13:0] w_dsp_i,
        output wire signed [13:0] w_dsp_o
    );

    localparam decimation_factor = 4;

    reg [11:0] counter;
    reg r_filter_enable;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            counter <= 0;
            r_filter_enable <= 0;
        end
        else begin
            if(counter >= decimation_factor - 1) begin
                r_filter_enable <= 1;
                counter <= 0;
            end
            else begin
                r_filter_enable <= 0;
                counter <= counter + 1;
            end
        end
    end
    
    wire signed [13:0] w_stage_1_output;
    
    biquad_section_high_precision #(
        .B_coefficient_size(10),
        .B0(0),
        .B1(270),
        .B2(270),
        .B_product_register_size(24),
        
        .A_coefficient_size(25),
        .A1(-16681807),
        .A2(8293738),
        .A_product_register_size(63),
        
        .scale(23)
    ) stage_1 (
        .w_clk_i(w_clk_i),
        .w_reset_i(w_reset_i),
        .w_x_i(w_dsp_i),
        .w_filter_enable(r_filter_enable),
        .w_y_o(w_stage_1_output)
    );

    biquad_section_high_precision #(
        .B_coefficient_size(27),
        .B0(33554432),
        .B1(-67108864),
        .B2(33554432),
        .B_product_register_size(41),
        
        .A_coefficient_size(27),
        .A1(-67101231),
        .A2(33546800),
        .A_product_register_size(68),
        
        .scale(25)
    ) stage_2 (
        .w_clk_i(w_clk_i),
        .w_reset_i(w_reset_i),
        .w_x_i(w_stage_1_output),
        .w_filter_enable(r_filter_enable),
        .w_y_o(w_dsp_o)
    );
    
endmodule