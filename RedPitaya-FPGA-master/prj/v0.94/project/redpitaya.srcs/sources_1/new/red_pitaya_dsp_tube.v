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


module red_pitaya_dsp_tube (
        input  wire               w_clk_i,
        input  wire               w_reset_i,
        input  wire signed [13:0] w_dsp_i,
        output wire signed [13:0] w_dsp_o
    );
    
    localparam decimation_factor = 1024;
    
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
    
    biquad_section #(
        .B_coefficient_size(7),
        .B0(0),
        .B1(42),
        .B2(42),
        .B_product_register_size(21),
        
        .A_coefficient_size(17),
        .A1(-63152),
        .A2(30467),
        .A_product_register_size(31),
        
        .scale(15)
    ) stage_1 (
        .w_clk_i(w_clk_i),
        .w_reset_i(w_reset_i),
        .w_x_i(w_dsp_i),
        .w_filter_enable(r_filter_enable),
        .w_y_o(w_dsp_o)
    );
    
endmodule
