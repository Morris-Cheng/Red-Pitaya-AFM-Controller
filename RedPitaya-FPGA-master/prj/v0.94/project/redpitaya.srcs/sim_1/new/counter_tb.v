`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2026/12/16 18:58:52
// Design Name: 
// Module Name: counter_tb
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


module counter_tb();
    reg w_clk_i = 0;
    always #4 w_clk_i = ~w_clk_i;

    reg [11:0] counter = 0;
    reg r_filter_enable = 0;
    
    reg w_reset_i = 0;
    
    always @(posedge w_clk_i) begin
        if(w_reset_i) begin
            counter <= 0;
            r_filter_enable <= 0;
        end
        else begin
            if(counter >= 1023) begin
                r_filter_enable <= 1;
                counter <= 0;
            end
            else begin
                r_filter_enable <= 0;
                counter <= counter + 1;
            end
        end
    end
    
    wire signed [13:0] w_dsp_o;
    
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
    ) test_section (
        .w_clk_i(w_clk_i),
        .w_reset_i(w_reset_i),
        .w_x_i(8191),
        .w_filter_enable(r_filter_enable),
        .w_y_o(w_dsp_o)
    );
    
    initial begin
        w_reset_i = 1;
        #10;
        w_reset_i = 0;
        #10000;
        $finish;
    end
endmodule
